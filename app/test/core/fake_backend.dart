import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One recorded request seen by [FakeBackend].
class RecordedCall {
  RecordedCall(this.method, this.path, this.authorization, this.body);

  final String method;
  final String path;
  final String? authorization;
  final Object? body;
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

  /// Status `/auth/refresh` answers instead of rotating (e.g. 503), if set.
  int? refreshStatus;

  /// Requests to `/api/v1/data/slow` wait on this gate, then are judged
  /// against the access token valid *at release time*.
  Completer<void>? slowGate;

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
  };

  ResponseBody _json(Object body, [int status = 200]) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );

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
    calls.add(RecordedCall(options.method, options.path, auth, options.data));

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
        if (rejectLogin) return _json({'status': 401}, 401);
        return _json(_tokenPair(validAccess, validRefresh));
      case '/api/v1/auth/logout':
        return ResponseBody.fromString('', 204);
      case '/api/v1/data/slow':
        await slowGate?.future;
        if (auth != 'Bearer $validAccess') return _json({'status': 401}, 401);
        return _json({'ok': true});
      case '/api/v1/me':
      default:
        if (auth != 'Bearer $validAccess') return _json({'status': 401}, 401);
        if (options.path == '/api/v1/me') return _json(meJson);
        return _json({'ok': true});
    }
  }

  @override
  void close({bool force = false}) {}
}
