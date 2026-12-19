import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';
import 'auth_interceptor.dart';
import 'token_store.dart';

part 'auth_controller.g.dart';

sealed class AuthState {
  const AuthState();
}

class SignedOut extends AuthState {
  const SignedOut();
}

class SignedIn extends AuthState {
  const SignedIn(this.me);
  final MeDto me;
}

/// Holds the in-memory access token and performs the token refresh.
class SessionManager implements AuthSession {
  SessionManager(this._ref);

  final Ref _ref;

  @override
  String? accessToken;

  /// Called after the server rejected the refresh token and the session was
  /// cleared, so the auth state can follow.
  void Function()? onExpired;

  @override
  Future<String?> refreshAccessToken() async {
    final store = _ref.read(tokenStoreProvider);
    final stored = await store.read();
    if (stored == null) {
      await _expire();
      return null;
    }
    try {
      final res = await _ref
          .read(refreshAuthApiProvider)
          .refreshToken(refreshRequest: RefreshRequest((b) => b.refreshToken = stored));
      final pair = res.data!;
      await store.write(pair.refreshToken);
      accessToken = pair.accessToken;
      return pair.accessToken;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 400 || status == 401 || status == 403) {
        // The refresh token is invalid, expired or already rotated.
        await _expire();
        return null;
      }
      rethrow; // offline / 408 / 429 / 5xx: keep the session and let the caller retry later
    }
  }

  Future<void> _expire() async {
    await clear();
    onExpired?.call();
  }

  /// Forgets the session locally (no server call).
  Future<void> clear() async {
    accessToken = null;
    await _ref.read(tokenStoreProvider).clear();
  }
}

final sessionProvider = Provider<SessionManager>((ref) => SessionManager(ref));

@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<AuthState> build() {
    final session = ref.read(sessionProvider);
    session.onExpired = _onSessionExpired;
    ref.onDispose(() => session.onExpired = null);
    return _restore();
  }

  /// Reads the stored refresh token, refreshes, then loads `/me`.
  Future<void> restore() async {
    state = const AsyncLoading();
    state = AsyncData(await _restore());
  }

  Future<AuthState> _restore() async {
    final session = ref.read(sessionProvider);
    try {
      if (await ref.read(tokenStoreProvider).read() == null) return const SignedOut();
      if (await session.refreshAccessToken() == null) return const SignedOut();
      return SignedIn(await _loadMe());
    } on DioException {
      // Offline at start-up: stay signed out, the stored token is kept.
      session.accessToken = null;
      return const SignedOut();
    }
  }

  Future<void> login(String email, String password) async {
    final res = await ref
        .read(apiClientProvider)
        .getAuthApi()
        .login(loginRequest: LoginRequest((b) => b..email = email..password = password));
    await _accept(res.data!);
  }

  Future<void> register(String displayName, String email, String password) async {
    final res = await ref.read(apiClientProvider).getAuthApi().register(
          registerRequest: RegisterRequest((b) => b
            ..displayName = displayName
            ..email = email
            ..password = password),
        );
    await _accept(res.data!);
  }

  Future<void> google(String idToken) async {
    final res = await ref
        .read(apiClientProvider)
        .getAuthApi()
        .googleSignIn(googleSignInRequest: GoogleSignInRequest((b) => b.idToken = idToken));
    await _accept(res.data!);
  }

  /// Revokes the refresh token on the server (best effort) and signs out.
  Future<void> logout() async {
    final refresh = await ref.read(tokenStoreProvider).read();
    if (refresh != null) {
      try {
        await ref
            .read(apiClientProvider)
            .getAuthApi()
            .logout(refreshRequest: RefreshRequest((b) => b.refreshToken = refresh));
      } on DioException {
        // Signing out locally must not depend on the network.
      }
    }
    await _signOutLocally();
  }

  Future<void> _accept(TokenPair pair) async {
    final session = ref.read(sessionProvider);
    await ref.read(tokenStoreProvider).write(pair.refreshToken);
    session.accessToken = pair.accessToken;
    try {
      state = AsyncData(SignedIn(await _loadMe()));
    } catch (_) {
      await session.clear();
      rethrow;
    }
  }

  Future<MeDto> _loadMe() async => (await ref.read(apiClientProvider).getAuthApi().getMe()).data!;

  void _onSessionExpired() {
    if (state.isLoading) return; // restore handles its own outcome
    unawaited(_signOutLocally().catchError((Object e, StackTrace st) {
      debugPrint('Local sign-out after session expiry failed: $e');
    }));
  }

  Future<void> _signOutLocally() async {
    // Flip the state first so listeners (router, callers) see it at once.
    state = const AsyncData(SignedOut());
    await ref.read(sessionProvider).clear();
    await ref.read(currentInstitutionProvider.notifier).clear();
  }
}

/// Overridden in `main` with the loaded instance (and in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// The institution the user is working in (its id), persisted across runs and
/// cleared on logout.
@Riverpod(keepAlive: true)
class CurrentInstitution extends _$CurrentInstitution {
  static const _key = 'current_institution_id';

  @override
  String? build() => ref.read(sharedPreferencesProvider).getString(_key);

  Future<void> select(String institutionId) async {
    state = institutionId;
    await ref.read(sharedPreferencesProvider).setString(_key, institutionId);
  }

  Future<void> clear() async {
    state = null;
    await ref.read(sharedPreferencesProvider).remove(_key);
  }
}
