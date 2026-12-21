import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/token_store.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/outbox/outbox_providers.dart';
import 'package:school_followup/core/outbox/outbox_store.dart';
import 'package:school_followup/core/retry_policy.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/core/time/institution_today.dart';
import 'package:school_followup/core/ui/states.dart';
import 'package:school_followup/features/home/data/home_repository.dart';
import 'package:school_followup/features/home/domain/home_kind.dart';
import 'package:school_followup/features/home/presentation/admin_home.dart';
import 'package:school_followup/features/home/presentation/follow_up_page.dart';
import 'package:school_followup/features/home/presentation/parent_home.dart';
import 'package:school_followup/features/home/presentation/teacher_home.dart';
import 'package:school_followup/features/institutions/presentation/admin_gate.dart' show LoadError;
import 'package:school_followup/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/fake_backend.dart';

var _dbCount = 0;

const _stubPaths = [
  '/notifications',
  '/children',
  '/children/:sid',
  '/i/:iid/classes',
  '/i/:iid/classes/:cid',
  '/i/:iid/classes/:cid/record',
  '/i/:iid/students/:sid',
  '/i/:iid/members',
  '/i/:iid/settings',
  '/i/:iid/classes/:cid/students/new',
  '/institutions',
  '/more',
];

/// A class row of the teacher home.
Map<String, Object?> homeClassJson(
  String id,
  String name, {
  int studentCount = 14,
  bool recordedToday = false,
  String? lastSessionDate = '2026-12-21',
  List<Map<String, Object?>> today = const [],
  Map<String, Object?>? next,
}) => {
  'classId': id,
  'name': name,
  'studentCount': studentCount,
  'recordedToday': recordedToday,
  'lastSessionDate': lastSessionDate,
  'today': today,
  'next': next,
};

/// One occurrence of a slot (`OccurrenceDto`); [start] and [end] are prayer
/// codes or `HH:mm` clock times.
Map<String, Object?> occurrenceJson(String date, String start, {String? end, String? startsAt, String? endsAt}) {
  Map<String, Object?> point(String p) => RegExp(r'^\d\d:\d\d$').hasMatch(p) ? {'time': p} : {'prayer': p};
  return {
    'date': date,
    'weekday': DateTime.parse(date).weekday,
    'start': point(start),
    'end': end == null ? null : point(end),
    'startsAt': startsAt,
    'endsAt': endsAt,
  };
}

/// A flagged student of the teacher home.
Map<String, Object?> followUpJson(String sid, String first, String last, {String reason = 'ABSENT_TWICE'}) => {
  'studentId': sid,
  'firstName': first,
  'lastName': last,
  'classId': 'c1',
  'className': 'حلقة عمر بن الخطاب',
  'reason': reason,
};

Map<String, Object?> teacherSectionJson({
  int recordedTodayCount = 1,
  int? classCount,
  int? expectedTodayCount,
  num? rate = 0.91,
  num? previous = 0.87,
  num newHizbThisMonth = 24.0,
  int? followUpCount,
  List<Map<String, Object?>>? classes,
  List<Map<String, Object?>>? followUp,
}) {
  final cs =
      classes ??
      [
        homeClassJson('c1', 'حلقة عمر بن الخطاب'),
        homeClassJson('c2', 'حلقة البراعم', studentCount: 16, recordedToday: true, lastSessionDate: '2026-12-22'),
        homeClassJson('c3', 'حلقة النور (كبار)', studentCount: 12, lastSessionDate: null),
      ];
  final fu = followUp ?? [followUpJson('s1', 'أنس', 'بن مالك')];
  return {
    'classCount': classCount ?? cs.length,
    'recordedTodayCount': recordedTodayCount,
    'expectedTodayCount': expectedTodayCount ?? cs.length,
    'attendanceRate7d': rate,
    'attendanceRatePrevious7d': previous,
    'newHizbThisMonth': newHizbThisMonth,
    'followUpCount': followUpCount ?? fu.length,
    'classes': cs,
    'followUp': fu,
  };
}

Map<String, Object?> adminSectionJson({
  int studentCount = 128,
  int classCount = 9,
  int sessionsLast7Days = 31,
  num? rate = 0.88,
  int pendingInvitations = 2,
  List<Map<String, Object?>>? staleClasses,
}) => {
  'studentCount': studentCount,
  'classCount': classCount,
  'sessionsLast7Days': sessionsLast7Days,
  'attendanceRate7d': rate,
  'pendingInvitations': pendingInvitations,
  'staleClasses':
      staleClasses ??
      [
        {'classId': 'c9', 'name': 'حلقة الفرقان', 'lastSessionDate': '2026-12-14'},
      ],
};

/// A `GET /institutions/{iid}/home` body. Today is Tuesday 2026-12-22.
Map<String, Object?> homeJson({
  String iid = 'i1',
  String institutionName = 'مسجد الإمام مالك',
  Map<String, Object?>? teacher,
  Map<String, Object?>? admin,
  int unread = 0,
}) => {
  'institutionId': iid,
  'institutionName': institutionName,
  'today': '2026-12-22',
  'unreadNotifications': unread,
  'teacher': teacher,
  'admin': admin,
};

/// A staff member of [iid] with [roles] there and [home] as its home body.
FakeBackend staffBackend({String iid = 'i1', List<String> roles = const ['TEACHER'], Map<String, Object?>? home}) {
  final backend = FakeBackend();
  backend.institutions
    ..clear()
    ..add({'id': iid, 'name': 'مسجد الإمام مالك', 'kind': 'MOSQUE', 'roles': roles});
  backend.homeJson[iid] = home ?? homeJson(iid: iid, teacher: teacherSectionJson());
  return backend;
}

class HomeHarness {
  HomeHarness(this.container, this.backend, this.router);

  final ProviderContainer container;
  final FakeBackend backend;
  final GoRouter router;

  /// The top-most route, including pages added with `push` (which the
  /// router's own uri does not reflect).
  String get topLocation {
    final config = router.routerDelegate.currentConfiguration;
    final last = config.last;
    return (last is ImperativeRouteMatch ? last.matches.uri : config.uri).toString();
  }
}

/// What the home page does: pick the home kind and load its data.
class TestHomeHost extends ConsumerWidget {
  const TestHomeHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(homeKindProvider);
    final iid = ref.watch(currentInstitutionProvider);
    return kind.when(
      loading: () => const Scaffold(body: SkeletonList()),
      error: (e, _) => Scaffold(
        body: LoadError(error: e, onRetry: () {}),
      ),
      data: (k) {
        if (k == HomeKind.parent) {
          final home = ref.watch(parentHomeProvider);
          return Scaffold(
            body: home.when(
              loading: () => const SkeletonList(),
              error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(parentHomeProvider)),
              data: (d) => ParentHomeView(data: d),
            ),
          );
        }
        final home = ref.watch(staffHomeProvider(iid!));
        return Scaffold(
          body: home.when(
            loading: () => const SkeletonList(),
            error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(staffHomeProvider(iid))),
            data: (h) => k == HomeKind.teacher
                ? TeacherHomeView(iid: iid, home: h)
                : AdminHomeView(
                    iid: iid,
                    admin: h.admin!,
                    institutionName: h.institutionName,
                    today: h.today,
                    unread: h.unreadNotifications,
                  ),
          ),
        );
      },
    );
  }
}

/// Mounts [TestHomeHost] at `/` signed in against [backend], with [iid]
/// chosen. Other routes show their location as text.
Future<HomeHarness> startHome(
  WidgetTester tester,
  FakeBackend backend, {
  String? iid = 'i1',
  List<Override> overrides = const [],
  bool settle = true,
  Locale locale = const Locale('ar'),
  bool night = false,
}) async {
  final userId = backend.me['id']! as String;
  SharedPreferences.setMockInitialValues({
    if (iid != null) 'current_institution_id': iid,
    if (iid != null) 'current_institution_user': userId,
  });
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore('r1')),
      httpClientAdapterProvider.overrideWithValue(backend),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      localDbProvider.overrideWithValue(databaseFactoryMemory.openDatabase('home-${_dbCount++}')),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 22, 10)),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.runAsync(() => container.read(authControllerProvider.future));
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const TestHomeHost()),
      GoRoute(
        path: '/i/:iid/follow-up',
        builder: (_, s) => FollowUpPage(iid: s.pathParameters['iid']!),
      ),
      for (final path in _stubPaths)
        GoRoute(
          path: path,
          builder: (_, s) => Scaffold(body: Text('route:${s.uri}')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: night ? buildTheme(AppPalette.night, Brightness.dark) : buildTheme(AppPalette.day, Brightness.light),
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    ),
  );
  if (settle) await settleHome(tester);
  return HomeHarness(container, backend, router);
}

/// Lets the real-async fake calls finish, then settles.
Future<void> settleHome(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }
}

/// An override holding one outbox item of user u1 in [status].
Future<Override> outboxWith(WidgetTester tester, OutboxStatus status) async {
  final db = await tester.runAsync(() async {
    final db = await databaseFactoryMemory.openDatabase('home-outbox-${_dbCount++}');
    final now = DateTime.now();
    await OutboxStore(Future.value(db)).put(
      OutboxItem(
        sessionId: 'q1',
        institutionId: 'i1',
        userId: 'u1',
        body: const {'classId': 'c1'},
        status: status,
        attempts: 1,
        nextAttemptAt: now.add(const Duration(minutes: 5)),
        updatedAt: now,
        revision: 1,
        lastStatus: status == OutboxStatus.failed ? 422 : null,
      ),
    );
    return db;
  });
  return outboxStoreProvider.overrideWithValue(OutboxStore(Future.value(db!)));
}
