import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/config.dart';

void main() {
  test('an explicit API_BASE_URL always wins', () {
    expect(resolveApiBaseUrl(define: 'http://10.0.2.2:8080', release: true, web: false), 'http://10.0.2.2:8080');
  });

  test('debug and profile default to the local backend', () {
    expect(resolveApiBaseUrl(define: '', release: false, web: false), 'http://localhost:8080');
    expect(resolveApiBaseUrl(define: '', release: false, web: true, origin: 'http://localhost:5000'), 'http://localhost:8080');
  });

  test('a release APK targets production', () {
    expect(resolveApiBaseUrl(define: '', release: true, web: false), 'https://hifz.verathic.com');
  });

  test('a release web build uses its own origin', () {
    expect(resolveApiBaseUrl(define: '', release: true, web: true, origin: 'https://hifz.verathic.com'), 'https://hifz.verathic.com');
  });
}
