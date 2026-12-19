import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'token_store.dart';

TokenStore createPlatformTokenStore() => SecureTokenStore();

/// Keychain on macOS, Keystore-backed storage on Android.
class SecureTokenStore implements TokenStore {
  /// macOS uses the file-based login keychain: the data-protection keychain
  /// needs a `keychain-access-groups` entitlement backed by a provisioning
  /// profile / signing team (error -34018 without one).
  SecureTokenStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              mOptions: MacOsOptions(usesDataProtectionKeychain: false, accessibility: null),
            );

  static const _key = 'refresh_token';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String refreshToken) => _storage.write(key: _key, value: refreshToken);

  @override
  Future<void> clear() async {
    // The plugin's delete also queries iCloud-synchronizable items, which
    // fails with -34018 on an unsigned macOS build when nothing is stored.
    // Skip the call when the key is absent; if the read itself fails, still
    // try to delete so a broken keychain read can't keep a token alive.
    try {
      if (await _storage.read(key: _key) == null) return;
    } catch (_) {
      // fall through to the delete
    }
    try {
      await _storage.delete(key: _key);
    } on PlatformException catch (e) {
      final text = '${e.code} ${e.message} ${e.details}'.toLowerCase();
      if (text.contains('-34018') || text.contains('-25300') || text.contains('not found')) return;
      rethrow;
    }
  }
}
