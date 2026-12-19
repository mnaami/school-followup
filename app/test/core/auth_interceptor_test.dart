import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/token_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_backend.dart';

Future<ProviderContainer> _container(FakeBackend backend, MemoryTokenStore store) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      tokenStoreProvider.overrideWithValue(store),
      httpClientAdapterProvider.overrideWithValue(backend),
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('restore reads the stored refresh token, refreshes, then loads /me', () async {
    final backend = FakeBackend();
    final store = MemoryTokenStore('r1');
    final container = await _container(backend, store);

    final state = await container.read(authControllerProvider.future);

    expect(state, isA<SignedIn>());
    expect((state as SignedIn).me.email, 'teacher@example.com');
    expect(backend.callsTo('/api/v1/auth/refresh'), hasLength(1));
    expect(backend.callsTo('/api/v1/me').single.authorization, 'Bearer a2');
    expect(await store.read(), 'r2', reason: 'rotated refresh token is persisted');
  });

  test('concurrentUnauthorizedTriggersOneRefresh', () async {
    final backend = FakeBackend();
    final container = await _container(backend, MemoryTokenStore('r1'));
    await container.read(authControllerProvider.future);
    final dio = container.read(apiClientProvider).dio;
    backend.calls.clear();

    // The access token the client holds (a2) expires on the server.
    backend.validAccess = 'a-server-only';

    final results = await Future.wait([
      dio.get<Object>('/api/v1/data/1'),
      dio.get<Object>('/api/v1/data/2'),
      dio.get<Object>('/api/v1/data/3'),
    ]);

    expect(results.map((r) => r.statusCode), [200, 200, 200]);
    expect(backend.callsTo('/api/v1/auth/refresh'), hasLength(1));
    final newAccess = backend.validAccess;
    for (final path in ['/api/v1/data/1', '/api/v1/data/2', '/api/v1/data/3']) {
      final sent = backend.callsTo(path).toList();
      expect(sent, hasLength(2), reason: '$path: first try then one retry');
      expect(sent.last.authorization, 'Bearer $newAccess');
    }
  });

  test('refreshFailureLogsOut', () async {
    final backend = FakeBackend();
    final store = MemoryTokenStore('r1');
    final container = await _container(backend, store);
    await container.read(authControllerProvider.future);
    final dio = container.read(apiClientProvider).dio;

    backend.validAccess = 'a-server-only';
    backend.rejectRefresh = true;

    await expectLater(
      dio.get<Object>('/api/v1/data/1'),
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 401)),
    );

    expect(container.read(authControllerProvider).requireValue, isA<SignedOut>());
    expect(await store.read(), isNull);
    expect(container.read(currentInstitutionProvider), isNull);
  });

  test('network error during refresh surfaces the original error without logging out', () async {
    final backend = FakeBackend();
    final store = MemoryTokenStore('r1');
    final container = await _container(backend, store);
    await container.read(authControllerProvider.future);
    final dio = container.read(apiClientProvider).dio;

    backend.validAccess = 'a-server-only';
    backend.refreshNetworkError = true;

    await expectLater(
      dio.get<Object>('/api/v1/data/1'),
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 401)),
    );

    expect(container.read(authControllerProvider).requireValue, isA<SignedIn>());
    expect(await store.read(), isNotNull);
  });

  test('authEndpointsNotRetried', () async {
    final backend = FakeBackend()..rejectLogin = true;
    final container = await _container(backend, MemoryTokenStore());
    expect(await container.read(authControllerProvider.future), isA<SignedOut>());
    expect(backend.calls, isEmpty, reason: 'nothing stored, so restore makes no call');

    final authApi = container.read(apiClientProvider).getAuthApi();
    await expectLater(
      authApi.login(loginRequest: LoginRequest((b) => b..email = 'a@b.c'..password = 'x')),
      throwsA(isA<DioException>()),
    );

    expect(backend.callsTo('/api/v1/auth/login'), hasLength(1));
    expect(backend.callsTo('/api/v1/auth/refresh'), isEmpty);
    expect(backend.callsTo('/api/v1/auth/login').single.authorization, isNull);
  });

  test('login stores tokens and signs in; logout clears them', () async {
    final backend = FakeBackend();
    final store = MemoryTokenStore();
    final container = await _container(backend, store);
    await container.read(authControllerProvider.future);

    await container.read(authControllerProvider.notifier).login('a@b.c', 'secret');
    expect(container.read(authControllerProvider).requireValue, isA<SignedIn>());
    expect(await store.read(), 'r1');

    await container.read(currentInstitutionProvider.notifier).select('i1');
    await container.read(authControllerProvider.notifier).logout();
    expect(container.read(authControllerProvider).requireValue, isA<SignedOut>());
    expect(await store.read(), isNull);
    expect(container.read(currentInstitutionProvider), isNull);
  });
}
