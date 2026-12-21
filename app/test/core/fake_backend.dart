import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One recorded request seen by [FakeBackend].
class RecordedCall {
  RecordedCall(this.method, this.path, this.authorization, this.body, [this.language]);

  final String method;
  final String path;
  final String? authorization;
  final Object? body;

  /// The `X-App-Language` sent.
  final String? language;
}

/// A fake in-memory API server behind a Dio [HttpClientAdapter].
///
/// Models the real backend's rules that matter for auth: the access token
/// expires, refresh tokens rotate, and a refresh token that is replayed (or
/// unknown) is rejected with 401.
class FakeBackend implements HttpClientAdapter {
  FakeBackend({
    this.validAccess = 'a1',
    this.validRefresh = 'r1',
    this.refreshDelay = const Duration(milliseconds: 50),
  });

  /// The only access token the server currently accepts.
  String validAccess;

  /// The only refresh token the server currently accepts.
  String validRefresh;

  /// When true `/auth/refresh` answers 401 whatever it is sent.
  bool rejectRefresh = false;

  /// When true `/auth/refresh` fails like a dropped connection.
  bool refreshNetworkError = false;

  /// When true `/auth/login` answers 401.
  bool rejectLogin = false;

  /// When true `/auth/login` answers 429 (rate limited).
  bool loginTooManyRequests = false;

  /// When set, `/auth/login` answers 400 with these field errors.
  Map<String, String>? loginFieldErrors;

  /// When set, `/auth/register` answers with this status instead of a token pair.
  int? registerStatus;

  /// When set, `/auth/password/reset` and `/auth/email/verify` answer with this status.
  int? resetStatus;
  int? verifyStatus;

  /// When set, `GET /invitations/{token}` answers with this status.
  int? invitationPreviewStatus;

  /// When set, `POST /invitations/{token}/accept` answers with this status.
  int? invitationAcceptStatus;

  /// The invitation previewed and accepted by the fake.
  String invitationInstitutionId = 'i9';

  /// `STAFF` or `PARENT`: the kind of invitation previewed and accepted.
  String invitationKind = 'STAFF';

  /// Served by `GET /me` (replace it to sign in as another user). A
  /// `membershipCount` still at the [meJson] placeholder answers [institutions]`.length`.
  Map<String, Object?> me = Map.of(meJson);

  /// The signed-in parent's children, served by `GET /me/children`. A child's
  /// progress, history and attendance are served from [childProgress],
  /// [childHistory] and [childAttendance]; an id missing from [childProgress]
  /// answers 404 (unlinked or unknown), as on the server.
  List<Map<String, Object?>> children = [];
  final Map<String, Map<String, Object?>> childProgress = {};
  final Map<String, List<Map<String, Object?>>> childHistory = {};
  final Map<String, List<Map<String, Object?>>> childAttendance = {};

  /// The signed-in user's notifications, newest first, as `GET /me/notifications`
  /// items. The page size honours `limit`, `before` pages by `createdAt`, and
  /// `unreadCount` counts every row without `readAt`.
  List<Map<String, Object?>> notifications = [];

  /// Per-child overrides of the `GET /me/home` card (`lastSessionDate`, `lastNew`, `attendanceRate30d`,
  /// `hizbMemorized`, ...), by student id. The card is built from [children].
  final Map<String, Map<String, Object?>> childCards = {};

  /// `GET /institutions/{iid}/home` bodies by institution id; a missing one answers the empty home
  /// (with the unread count of [notifications]).
  final Map<String, Map<String, Object?>> homeJson = {};

  /// Pages after the first (`before` set) wait on this gate, if set.
  Completer<void>? notificationsPageGate;

  /// The query of each `GET /me/notifications` request, in order.
  final List<Map<String, dynamic>> notificationQueries = [];

  /// Requests to these paths fail like a dropped connection.
  final Set<String> failingPaths = {};

  /// Status `/auth/refresh` answers instead of rotating (e.g. 503), if set.
  int? refreshStatus;

  /// Requests to `/api/v1/data/slow` wait on this gate, then are judged
  /// against the access token valid *at release time*.
  Completer<void>? slowGate;

  /// Institutions the signed-in user belongs to, as `GET /institutions` items.
  final List<Map<String, Object?>> institutions = [
    {
      'id': 'i1',
      'name': 'مسجد النور',
      'kind': 'MOSQUE',
      'roles': ['ADMIN'],
    },
    {
      'id': 'i2',
      'name': 'مدرسة الأمل',
      'kind': 'SCHOOL',
      'roles': ['TEACHER'],
    },
  ];

  /// Members and pending invitations served for every institution.
  final List<Map<String, Object?>> members = [
    {
      'membershipId': 'm1',
      'userId': 'u1',
      'displayName': 'أحمد',
      'email': 'ahmad@example.com',
      'roles': ['ADMIN'],
      'status': 'ACTIVE',
    },
    {
      'membershipId': 'm2',
      'userId': 'u2',
      'displayName': 'سارة',
      'email': 'sara@example.com',
      'roles': ['TEACHER'],
      'status': 'ACTIVE',
    },
  ];
  final List<Map<String, Object?>> invitations = [];

  /// Classes and students served for every institution (roster tests).
  final List<Map<String, Object?>> classes = [
    {'id': 'c1', 'name': 'القسم الأول', 'subjectHint': null, 'archived': false, 'studentCount': 2, 'teacherIds': ['u2']},
    {'id': 'c2', 'name': 'القسم الثاني', 'subjectHint': null, 'archived': false, 'studentCount': 0, 'teacherIds': <String>[]},
  ];
  final List<Map<String, Object?>> students = [
    _student('s1', 'يوسف', 'بن علي', 'c1'),
    _student('s2', 'مريم', 'حداد', 'c1', gender: 'FEMALE'),
  ];

  static Map<String, Object?> _student(String id, String first, String last, String? classId, {String gender = 'MALE'}) => {
        'id': id,
        'firstName': first,
        'lastName': last,
        'gender': gender,
        'classId': classId,
        'active': true,
        'direction': 'BACKWARD',
        'effectiveRiwaya': 'WARSH',
        'trackingUnit': 'SURAH',
        'createdAt': '2026-01-01T00:00:00.000Z',
      };

  /// Subjects served by `GET /subjects` (the built-in QURAN one first).
  static const quranSubjectId = '00000000-0000-7000-8000-000000000001';
  static const lessonSubjectId = '00000000-0000-7000-8000-000000000002';
  final List<Map<String, Object?>> subjects = [
    {'id': quranSubjectId, 'code': 'QURAN', 'kind': 'QURAN', 'nameAr': 'تحفيظ', 'name': 'تحفيظ', 'builtIn': true, 'archived': false},
    {'id': lessonSubjectId, 'code': 'LESSON', 'kind': 'GENERAL', 'nameAr': 'درس', 'name': 'درس', 'builtIn': true, 'archived': false},
  ];

  /// Active rating levels served by `GET /rating-scale` (rank descending).
  final List<Map<String, Object?>> ratingLevels = [
    for (final (i, (id, label, color)) in const [
      ('L1', 'ممتاز', '#2E7D32'),
      ('L2', 'جيد', '#558B2F'),
      ('L3', 'متوسط', '#F9A825'),
      ('L4', 'ضعيف', '#EF6C00'),
      ('L5', 'لم يحفظ', '#C62828'),
    ].indexed)
      {
        'id': id,
        'labelAr': label,
        'label': label,
        'color': color,
        'rank': 5 - i,
        'countsAsMemorized': i < 4,
        'flagsRevision': i >= 3,
        'archived': false,
      },
  ];

  /// Rows of `GET /classes/{cid}/session-template` (any class, any subject;
  /// a GENERAL subject gets no suggestions, as on the server).
  final List<Map<String, Object?>> templateStudents = [];

  /// Parents of every student: linked and pending rows served by
  /// `GET /students/{sid}/parents`. POSTing an email in [verifiedParentEmails]
  /// links it at once; any other email becomes a pending invitation.
  final List<Map<String, Object?>> linkedParents = [];
  final List<Map<String, Object?>> pendingParents = [];
  final Set<String> verifiedParentEmails = {};

  /// Served by `GET /students/{sid}/progress`, `/history` and `GET /classes/{cid}/overview`.
  Map<String, Object?>? progress;
  Map<String, Object?> history = {'entries': <Object?>[], 'attendance': <Object?>[]};
  List<Map<String, Object?>> overview = [];

  /// When true `GET /quran/{riwaya}/structure` answers 503.
  bool quranUnavailable = false;

  /// `existingSessionIds` of the template (oldest first).
  final List<String> existingSessionIds = [];

  /// Sessions served by `GET /sessions/{id}`.
  final Map<String, Map<String, Object?>> savedSessions = {};

  /// Summaries served by `GET /sessions` (filtered by `classId`, `from` and
  /// `to` like the server; the queries are kept in [sessionListQueries]).
  final List<Map<String, Object?>> sessionSummaries = [];
  final List<Map<String, dynamic>> sessionListQueries = [];

  /// Forces a problem answer for one request, keyed `'METHOD /path'`.
  final Map<String, ({int status, String detail})> forcedProblems = {};

  Map<String, Object?> institutionDetail = {
    'id': 'i1',
    'name': 'مسجد النور',
    'kind': 'MOSQUE',
    'city': 'الجزائر',
    'defaultRiwaya': 'WARSH',
    'revisionIntervalDays': 14,
    'timezone': 'Africa/Algiers',
  };

  /// Served and stored by `/institutions/{iid}/prayer-settings`.
  Map<String, Object?> prayerSettings = {
    'wilaya': null,
    'corrections': {'FAJR': 0, 'DHUHR': 0, 'ASR': 0, 'MAGHRIB': 0, 'ISHA': 0},
  };

  /// Served by `GET /wilayas`.
  final List<Map<String, Object?>> wilayas = [
    for (final (code, ar, latin) in const [
      ('01', 'أدرار', 'Adrar'),
      ('06', 'بجاية', 'Béjaïa'),
      ('16', 'الجزائر', 'Algiers'),
      ('31', 'وهران', 'Oran'),
    ])
      {'code': code, 'nameAr': ar, 'nameLatin': latin},
  ];

  /// The hours the fake calculates once a wilaya is set.
  static const prayerHours = {
    'FAJR': '06:23',
    'DHUHR': '12:47',
    'ASR': '15:21',
    'MAGHRIB': '17:39',
    'ISHA': '19:03',
  };

  /// Set while a `PUT …/schedule` should wait for it.
  Completer<void>? scheduleGate;

  /// [slots] of a request as the server returns them: Monday to Sunday, with
  /// the hours of the next occurrence (null for a prayer without a wilaya).
  List<Map<String, Object?>> scheduled(List<Object?> slots) {
    String? hour(Object? point) {
      if (point == null) return null;
      final p = point as Map;
      if (p['time'] != null) return p['time'] as String;
      return prayerSettings['wilaya'] == null ? null : prayerHours[p['prayer']];
    }

    final rows = [
      for (final s in slots.cast<Map<Object?, Object?>>())
        {
          'weekday': s['weekday'],
          'start': s['start'],
          'end': s['end'],
          'nextDate': '2026-12-21',
          'startsAt': hour(s['start']),
          'endsAt': hour(s['end']),
        },
    ];
    return rows..sort((a, b) => (a['weekday']! as int).compareTo(b['weekday']! as int));
  }

  final Duration refreshDelay;
  final List<RecordedCall> calls = [];
  int _rotations = 1;

  Iterable<RecordedCall> callsTo(String path) => calls.where((c) => c.path == path);

  static const meJson = {
    'id': 'u1',
    'email': 'teacher@example.com',
    'displayName': 'معلم',
    'emailVerified': true,
    'platformAdmin': false,
    'childrenCount': 0,
    // A placeholder: `GET /me` answers `institutions.length` unless a test sets another number.
    'membershipCount': -1,
    'locale': 'ar',
  };

  ResponseBody _json(Object body, [int status = 200]) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );

  ResponseBody _problem(int status, String detail) =>
      _json({'type': 'about:blank', 'title': 'Error', 'status': status, 'detail': detail}, status);

  Map<String, Object> _tokenPair(String access, String refresh) => {
        'accessToken': access,
        'refreshToken': refresh,
        'expiresIn': 900,
      };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final auth = options.headers['Authorization'] as String?;
    calls.add(RecordedCall(options.method, options.path, auth, options.data, options.headers['X-App-Language'] as String?));
    if (failingPaths.contains(options.path)) {
      throw DioException.connectionError(requestOptions: options, reason: 'offline');
    }

    switch (options.path) {
      case '/api/v1/auth/refresh':
        await Future<void>.delayed(refreshDelay);
        if (refreshNetworkError) {
          throw DioException.connectionError(requestOptions: options, reason: 'offline');
        }
        if (refreshStatus != null) return _json({'status': refreshStatus}, refreshStatus!);
        final sent = (options.data as Map)['refreshToken'];
        if (rejectRefresh || sent != validRefresh) {
          return _json({'status': 401}, 401);
        }
        _rotations++;
        validAccess = 'a$_rotations';
        validRefresh = 'r$_rotations';
        return _json(_tokenPair(validAccess, validRefresh));
      case '/api/v1/auth/login':
        if (loginFieldErrors != null) {
          return _json({
            'type': 'about:blank',
            'title': 'Bad Request',
            'status': 400,
            'detail': 'Invalid request',
            'errors': loginFieldErrors,
          }, 400);
        }
        if (loginTooManyRequests) return _problem(429, 'Too many requests');
        if (rejectLogin) return _problem(401, 'Bad credentials');
        return _json(_tokenPair(validAccess, validRefresh));
      case '/api/v1/auth/register':
        if (registerStatus != null) return _problem(registerStatus!, 'Email already registered');
        return _json(_tokenPair(validAccess, validRefresh));
      case '/api/v1/auth/password/forgot':
        return ResponseBody.fromString('', 204);
      case '/api/v1/auth/password/reset':
        if (resetStatus != null) return _problem(resetStatus!, 'Invalid token');
        return ResponseBody.fromString('', 204);
      case '/api/v1/auth/email/verify':
        if (verifyStatus != null) return _problem(verifyStatus!, 'Invalid token');
        return ResponseBody.fromString('', 204);
      case '/api/v1/me/locale':
        me = {...me, 'locale': (options.data as Map)['locale']};
        return ResponseBody.fromString('', 204);
      case '/api/v1/auth/logout':
        return ResponseBody.fromString('', 204);
      case final p when p.startsWith('/api/v1/invitations/'):
        if (p.endsWith('/accept')) {
          if (auth != 'Bearer $validAccess') return _json({'status': 401}, 401);
          if (invitationAcceptStatus != null) return _problem(invitationAcceptStatus!, 'Invitation problem');
          return _json({'kind': invitationKind, 'institutionId': invitationInstitutionId});
        }
        if (invitationPreviewStatus != null) return _problem(invitationPreviewStatus!, 'Invitation problem');
        return _json({
          'kind': invitationKind,
          'email': 'new@example.com',
          'institutionName': 'مسجد النور',
          'role': invitationKind == 'PARENT' ? null : 'TEACHER',
        });
      case '/api/v1/data/slow':
        await slowGate?.future;
        if (auth != 'Bearer $validAccess') return _json({'status': 401}, 401);
        return _json({'ok': true});
      case '/api/v1/me':
      default:
        if (auth != 'Bearer $validAccess') return _json({'status': 401}, 401);
        if (options.path.endsWith('/schedule')) await scheduleGate?.future;
        if (options.path.startsWith('/api/v1/institutions')) return _institutions(options);
        if (options.path.startsWith('/api/v1/quran/')) {
          if (quranUnavailable) return _problem(503, 'Unavailable');
          final r = options.path.toLowerCase().contains('/hafs/') ? 'hafs' : 'warsh';
          return _json(jsonDecode(File('test/fixtures/$r-structure.json').readAsStringSync()) as Object);
        }
        if (options.path == '/api/v1/wilayas') return _json(wilayas);
        if (options.path == '/api/v1/me/home') return _myHome();
        if (options.path.startsWith('/api/v1/me/children')) return _children(options);
        if (options.path.startsWith('/api/v1/me/notifications')) return _notifications(options);
        if (options.path == '/api/v1/me') {
          return _json({...me, if (me['membershipCount'] == -1) 'membershipCount': institutions.length});
        }
        return _json({'ok': true});
    }
  }

  Future<ResponseBody> _notifications(RequestOptions o) async {
    final parts = o.path.substring('/api/v1/me/notifications'.length).split('/').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) {
      notificationQueries.add(Map.of(o.queryParameters));
      final before = o.queryParameters['before'] as String?;
      if (before != null && before.isNotEmpty) await notificationsPageGate?.future;
      final limit = int.tryParse('${o.queryParameters['limit'] ?? 30}') ?? 30;
      // The generated client sends an unset `before` as an empty value.
      final older = before == null || before.isEmpty
          ? notifications
          : notifications.where((n) => DateTime.parse(n['createdAt']! as String).isBefore(DateTime.parse(before)));
      return _json({
        'items': older.take(limit).toList(),
        'unreadCount': notifications.where((n) => n['readAt'] == null).length,
      });
    }
    final now = DateTime.now().toUtc().toIso8601String();
    if (parts.length == 1 && parts[0] == 'read-all') {
      notifications = [for (final n in notifications) {...n, 'readAt': n['readAt'] ?? now}];
      return ResponseBody.fromString('', 204);
    }
    if (parts.length == 2 && parts[1] == 'read') {
      final i = notifications.indexWhere((n) => n['id'] == parts[0]);
      if (i < 0) return _problem(404, 'Not found');
      notifications[i] = {...notifications[i], 'readAt': notifications[i]['readAt'] ?? now};
      return ResponseBody.fromString('', 204);
    }
    return _problem(404, 'Not found');
  }

  ResponseBody _myHome() => _json({
        'children': [
          for (final c in children)
            {
              'studentId': c['studentId'],
              'firstName': c['firstName'],
              'lastName': c['lastName'],
              'institutionId': c['institutionId'],
              'institutionName': c['institutionName'],
              'className': c['className'],
              'riwaya': c['riwaya'],
              'hizbMemorized': ((c['percent']! as num) * 600).round() / 10,
              'hizbTotal': 60,
              'percent': c['percent'],
              'lastSessionDate': null,
              'lastNew': null,
              'attendanceRate30d': null,
              ...?childCards[c['studentId']],
            },
        ],
        'latestNotifications': notifications.take(3).toList(),
        'unreadNotifications': notifications.where((n) => n['readAt'] == null).length,
      });

  ResponseBody _children(RequestOptions o) {
    final parts = o.path.substring('/api/v1/me/children'.length).split('/').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return _json(children);
    final sid = parts[0];
    final progress = childProgress[sid];
    if (progress == null || parts.length != 2) return _problem(404, 'Not found');
    return switch (parts[1]) {
      'progress' => _json({'studentId': sid, ...progress}),
      'history' => _json({'entries': childHistory[sid] ?? <Object?>[]}),
      'attendance' => _json(childAttendance[sid] ?? <Object?>[]),
      _ => _problem(404, 'Not found'),
    };
  }

  ResponseBody _institutions(RequestOptions o) {
    final forced = forcedProblems['${o.method} ${o.path}'];
    if (forced != null) return _problem(forced.status, forced.detail);
    final parts = o.path.substring('/api/v1/institutions'.length).split('/').where((p) => p.isNotEmpty).toList();
    final body = o.data is Map ? Map<String, Object?>.from(o.data as Map) : <String, Object?>{};
    switch ((o.method, parts.length)) {
      case ('GET', 0):
        return _json(institutions);
      case ('POST', 0):
        final created = {'id': 'i3', 'timezone': 'Africa/Algiers', ...body};
        institutions.add({'id': 'i3', 'name': body['name'], 'kind': body['kind'], 'roles': ['ADMIN']});
        return _json(created, 201);
      case ('GET', 1):
        return _json(institutionDetail);
      case ('PUT', 1):
        institutionDetail = {...institutionDetail, ...body};
        return _json(institutionDetail);
      case ('GET', 2) when parts[1] == 'home':
        return _json(homeJson[parts[0]] ??
            {
              'institutionId': parts[0],
              'institutionName': institutionDetail['name'],
              'today': '2026-12-20',
              'unreadNotifications': notifications.where((n) => n['readAt'] == null).length,
            });
      case ('GET', 2) when parts[1] == 'prayer-settings':
        return _json(prayerSettings);
      case ('PUT', 2) when parts[1] == 'prayer-settings':
        // A full replacement: a missing wilaya clears it.
        prayerSettings = {'wilaya': body['wilaya'], 'corrections': body['corrections']};
        return _json(prayerSettings);
      case ('GET', 2) when parts[1] == 'members':
        return _json(members);
      case ('PUT', 3) when parts[1] == 'members':
        final i = members.indexWhere((m) => m['membershipId'] == parts[2]);
        members[i] = {...members[i], ...body};
        return _json(members[i]);
      case ('GET', 2) when parts[1] == 'subjects':
        return _json(subjects);
      case ('GET', 2) when parts[1] == 'rating-scale':
        return _json(ratingLevels);
      case ('GET', 4) when parts[1] == 'classes' && parts[3] == 'session-template':
        final subject = o.queryParameters['subject'];
        final general = subjects.any((s) => s['id'] == subject && s['kind'] == 'GENERAL');
        return _json({
          'classId': parts[2],
          'subjectId': subject,
          'date': o.queryParameters['date'] ?? '2026-12-18',
          'existingSessionIds': existingSessionIds,
          'students': [
            for (final t in templateStudents)
              general ? {...t, 'suggestedNew': null, 'suggestedRevision': null} : t,
          ],
        });
      case ('GET', 2) when parts[1] == 'sessions':
        final q = o.queryParameters;
        sessionListQueries.add(Map.of(q));
        bool keep(Map<String, Object?> s) {
          final date = s['date'] as String;
          return (q['classId'] == null || s['classId'] == q['classId']) &&
              (q['from'] == null || date.compareTo(q['from'] as String) >= 0) &&
              (q['to'] == null || date.compareTo(q['to'] as String) <= 0);
        }
        return _json(sessionSummaries.where(keep).toList());
      case ('GET', 3) when parts[1] == 'sessions':
        final session = savedSessions[parts[2]];
        return session == null ? _problem(404, 'Session not found') : _json(session);
      case ('GET', 4) when parts[1] == 'students' && parts[3] == 'parents':
        return _json({'linked': linkedParents, 'pending': pendingParents});
      case ('POST', 4) when parts[1] == 'students' && parts[3] == 'parents':
        final email = body['email'] as String?;
        if (email == null || !email.contains('@') || body['relation'] == null) {
          return _json({
            'type': 'about:blank',
            'title': 'Bad Request',
            'status': 400,
            'detail': 'Invalid request',
            'errors': {'email': 'invalid'},
          }, 400);
        }
        if (verifiedParentEmails.contains(email)) {
          linkedParents.add({
            'userId': 'p${linkedParents.length + 1}',
            'displayName': 'ولي $email',
            'email': email,
            'relation': body['relation'],
          });
          return _json({'status': 'LINKED'});
        }
        pendingParents.add({
          'invitationId': 'pi${pendingParents.length + 1}',
          'email': email,
          'relation': body['relation'],
          'expiresAt': '2027-01-01T00:00:00.000Z',
        });
        return _json({'status': 'INVITED'});
      case ('DELETE', 5) when parts[1] == 'students' && parts[3] == 'parents':
        linkedParents.removeWhere((p) => p['userId'] == parts[4]);
        return ResponseBody.fromString('', 204);
      case ('DELETE', 5) when parts[1] == 'students' && parts[3] == 'parent-invitations':
        pendingParents.removeWhere((p) => p['invitationId'] == parts[4]);
        return ResponseBody.fromString('', 204);
      case ('GET', 4) when parts[1] == 'students' && parts[3] == 'progress':
        return progress == null ? _problem(404, 'Not found') : _json({'studentId': parts[2], ...progress!});
      case ('GET', 4) when parts[1] == 'students' && parts[3] == 'history':
        return _json(history);
      case ('GET', 4) when parts[1] == 'classes' && parts[3] == 'overview':
        return _json(overview);
      case (_, >= 2) when parts[1] == 'classes' || parts[1] == 'students':
        return _roster(o, parts, body);
      case ('GET', 2) when parts[1] == 'invitations':
        return _json(invitations);
      case ('POST', 2) when parts[1] == 'invitations':
        final inv = {
          'id': 'inv${invitations.length + 1}',
          'email': body['email'],
          'role': body['role'],
          'expiresAt': '2027-01-01T00:00:00.000Z',
        };
        invitations.add(inv);
        return _json(inv, 201);
      case ('DELETE', 3) when parts[1] == 'invitations':
        invitations.removeWhere((i) => i['id'] == parts[2]);
        return ResponseBody.fromString('', 204);
    }
    return _problem(404, 'Not found');
  }

  ResponseBody _roster(RequestOptions o, List<String> parts, Map<String, Object?> body) {
    final list = parts[1] == 'classes' ? classes : students;
    final id = parts.length > 2 ? parts[2] : null;
    int idx() => list.indexWhere((e) => e['id'] == id);
    final action = parts.length > 3 ? parts[3] : null;
    switch ((o.method, parts.length, action)) {
      case ('GET', 2, _):
        if (parts[1] == 'students') {
          final cid = o.queryParameters['classId'];
          return _json([for (final s in students) if (cid == null || s['classId'] == cid) s]);
        }
        return _json([for (final c in classes) if (c['archived'] != true) c]);
      case ('POST', 2, _):
        final created = parts[1] == 'classes'
            ? {'id': 'c${classes.length + 1}', 'archived': false, 'studentCount': 0, 'teacherIds': <String>[], ...body}
            : {..._student('s${students.length + 1}', '', '', null), ...body};
        list.add(created);
        return _json(created, 201);
      case ('GET', 3, _):
        return idx() < 0 ? _problem(404, 'Not found') : _json(list[idx()]);
      case ('PUT', 3, _):
        list[idx()] = {...list[idx()], ...body};
        return _json(list[idx()]);
      case ('DELETE', 3, _):
        list[idx()] = {...list[idx()], parts[1] == 'classes' ? 'archived' : 'active': parts[1] == 'classes'};
        return ResponseBody.fromString('', 204);
      case ('PUT', 4, 'teachers'):
        list[idx()] = {...list[idx()], 'teacherIds': body['userIds']};
        return _json(list[idx()]);
      case ('PUT', 4, 'schedule'):
        list[idx()] = {...list[idx()], 'schedule': scheduled(body['slots']! as List)};
        return _json(list[idx()]);
      case ('POST', 4, 'move-class'):
        list[idx()] = {...list[idx()], 'classId': body['classId']};
        return _json(list[idx()]);
      case ('POST', 4, 'baseline'):
        return _json({'studentId': id, 'ranges': body['ranges'], 'date': body['date'] ?? '2026-12-19'});
    }
    return _problem(404, 'Not found');
  }

  @override
  void close({bool force = false}) {}
}
