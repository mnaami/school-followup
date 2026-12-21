import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/auth_controller.dart';
import 'auth/auth_interceptor.dart';
import 'config.dart';
import 'l10n/app_language.dart';

/// Lets tests plug a fake [HttpClientAdapter] under every Dio of the app.
final httpClientAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

Dio _newDio(Ref ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  final adapter = ref.read(httpClientAdapterProvider);
  if (adapter != null) dio.httpClientAdapter = adapter;
  // The server writes range labels, ratings and subjects in this language. Not
  // `Accept-Language`: browsers send that by themselves, in their own language.
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    options.headers['X-App-Language'] = ref.read(appLanguageProvider).languageCode;
    handler.next(options);
  }));
  ref.onDispose(dio.close);
  return dio;
}

/// The app's one Dio. [AuthInterceptor] is its only auth mechanism.
final dioProvider = Provider<Dio>((ref) {
  final dio = _newDio(ref);
  dio.interceptors.add(AuthInterceptor(dio: dio, session: ref.read(sessionProvider)));
  return dio;
});

/// The app's one generated API client. The generated bearer interceptors are
/// left out (`interceptors: []`) so the header is attached exactly once.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(dio: ref.watch(dioProvider), interceptors: const []);
});

/// Auth API on a separate, Dio without [AuthInterceptor], used for `/auth/refresh` so a
/// refresh can never trigger another refresh.
final refreshAuthApiProvider = Provider<AuthApi>((ref) {
  return ApiClient(dio: _newDio(ref), interceptors: const []).getAuthApi();
});
