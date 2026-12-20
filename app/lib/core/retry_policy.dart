import 'package:dio/dio.dart';

/// The automatic retry of failing providers, used by the app's
/// `ProviderContainer` and by every test container.
///
/// Riverpod's default retries any exception up to 10 times over ~40 s, while
/// the provider stays loading: a 404 or 403 screen would spin all that time.
/// Here only failures that may pass on their own are retried — a lost
/// connection, a timeout, a 5xx — at most [maxRetries] times with a short
/// backoff. A client error (4xx), an auth or sign-in error and anything else
/// fail at once; the screens offer their own retry button.
Duration? appRetry(int retryCount, Object error) {
  if (retryCount >= maxRetries) return null;
  if (error is! DioException) return null;
  final status = error.response?.statusCode;
  final transient = switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => true,
    DioExceptionType.badResponse => status != null && status >= 500,
    _ => false,
  };
  return transient ? Duration(milliseconds: 400 * (retryCount + 1)) : null;
}

/// How many times [appRetry] retries a transient failure.
const maxRetries = 2;
