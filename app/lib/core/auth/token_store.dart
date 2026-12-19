import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'token_store_io.dart' if (dart.library.js_interop) 'token_store_web.dart';

/// Persists the refresh token only. The access token never leaves memory.
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String refreshToken);
  Future<void> clear();
}

/// Secure storage on Android and macOS, `sessionStorage` on Web.
final tokenStoreProvider = Provider<TokenStore>((ref) => createPlatformTokenStore());

/// In-memory store for tests.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this._token]);

  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String refreshToken) async => _token = refreshToken;

  @override
  Future<void> clear() async => _token = null;
}
