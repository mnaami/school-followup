import 'dart:async';

import 'package:dio/dio.dart';

/// Marks a request that was already replayed after a refresh.
const _retriedKey = 'authRetried';

/// Supplies the tokens the interceptor needs; implemented by the session.
abstract class AuthSession {
  /// The in-memory access token, or null when signed out.
  String? get accessToken;

  /// Exchanges the refresh token for a new pair and returns the new access
  /// token. Returns null when the server rejected the refresh token (the
  /// session has then already been cleared). Throws on network failure.
  Future<String?> refreshAccessToken();
}

/// Adds `Authorization: Bearer` to protected calls and, on a 401, refreshes
/// the session once (shared by every concurrent 401) and replays the request.
///
/// Public operations are recognised from the generated client: they declare an
/// empty `secure` list in the request's `extra`.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.dio, required this.session});

  /// The Dio this interceptor is installed on; used to replay requests.
  final Dio dio;
  final AuthSession session;

  /// The refresh in flight, shared by every request that hit a 401 meanwhile.
  /// Refresh tokens rotate, so a second refresh with the old token would sign
  /// the user out everywhere.
  Future<String?>? _refreshing;

  static bool isPublic(RequestOptions options) {
    final secure = options.extra['secure'];
    return secure is List && secure.isEmpty;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = session.accessToken;
    if (token != null && !isPublic(options)) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || isPublic(request) || request.extra[_retriedKey] == true) {
      return handler.next(err);
    }

    final sent = request.headers['Authorization'];
    final current = session.accessToken;
    String? token;
    if (current != null && sent != 'Bearer $current') {
      // The token rotated while this request was in flight: just replay.
      token = current;
    } else {
      try {
        token = await (_refreshing ??= _refresh());
      } catch (_) {
        // Network or server trouble: keep the session, surface the 401.
        return handler.next(err);
      }
    }
    if (token == null) return handler.next(err); // refresh rejected; signed out

    try {
      final retry = request.copyWith(
        headers: {...request.headers, 'Authorization': 'Bearer $token'},
        extra: {...request.extra, _retriedKey: true},
      );
      handler.resolve(await dio.fetch<dynamic>(retry));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<String?> _refresh() async {
    try {
      return await session.refreshAccessToken();
    } finally {
      _refreshing = null;
    }
  }
}
