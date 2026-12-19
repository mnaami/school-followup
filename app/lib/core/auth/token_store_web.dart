import 'package:web/web.dart' as web;

import 'token_store.dart';

TokenStore createPlatformTokenStore() => SessionStorageTokenStore();

/// `sessionStorage`: cleared when the tab closes, never shared across tabs.
class SessionStorageTokenStore implements TokenStore {
  static const _key = 'refresh_token';

  @override
  Future<String?> read() async => web.window.sessionStorage.getItem(_key);

  @override
  Future<void> write(String refreshToken) async => web.window.sessionStorage.setItem(_key, refreshToken);

  @override
  Future<void> clear() async => web.window.sessionStorage.removeItem(_key);
}
