import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';
import 'auth_interceptor.dart';
import 'google_account.dart';
import 'token_store.dart';

part 'auth_controller.g.dart';

sealed class AuthState {
  const AuthState();
}

class SignedOut extends AuthState {
  const SignedOut({this.endedSession = false});

  /// A session of this app ended (logout or expiry), as opposed to none
  /// being restored at start. The next sign-in may be another user, so the
  /// router does not carry the old location over to the login page.
  final bool endedSession;
}

/// A refresh token is stored but the session could not be restored (no
/// network, a server error, an unreadable keychain). The user stays signed in
/// as far as the device is concerned: the app shows a retry page, never the
/// login form, and restores on its own when the device comes back online.
class Offline extends AuthState {
  const Offline();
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

/// Work that must run at logout while the session is still valid (e.g.
/// removing this device's push token). Each hook is best effort and bounded
/// by its owner; a failing hook never blocks the logout.
class LogoutHooks {
  final List<Future<void> Function()> _hooks = [];

  void add(Future<void> Function() hook) => _hooks.add(hook);

  void remove(Future<void> Function() hook) => _hooks.remove(hook);

  Future<void> runAll() async {
    for (final hook in List.of(_hooks)) {
      try {
        await hook();
      } catch (e) {
        debugPrint('Logout hook failed: ${e.runtimeType}');
      }
    }
  }
}

final logoutHooksProvider = Provider<LogoutHooks>((ref) => LogoutHooks());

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
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = AsyncData(await _restore());
  }

  /// Re-runs the restore when it failed for a reason that may pass (no network,
  /// a server error): connectivity regained, app resumed.
  Future<void> retryIfOffline() async {
    if (state.value is Offline) await restore();
  }

  Future<AuthState> _restore() async {
    final session = ref.read(sessionProvider);
    try {
      if (await ref.read(tokenStoreProvider).read() == null) return const SignedOut();
      if (await session.refreshAccessToken() == null) return const SignedOut();
      return SignedIn(await _loadMe());
    } catch (e) {
      // Network, 5xx, or an unreadable keychain: keep the stored token and
      // let the user (or connectivity) retry. A rejected refresh token (4xx)
      // returned null above and means signed out.
      debugPrint('Auth: cannot restore the session now: $e');
      session.accessToken = null;
      return const Offline();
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

  /// Removes this device's push token, revokes the refresh token on the
  /// server (both best effort), signs out, and forgets the Google account
  /// (best effort, never awaited).
  Future<void> logout() async {
    // First, while the session is still valid: on a shared device the next
    // user must never receive this user's notifications. Bounded and never
    // throws, so it cannot block or fail the logout.
    await ref.read(logoutHooksProvider).runAll();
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
    // On a shared tablet the next user must not be offered this Google
    // account. Not awaited: a slow or failing Google SDK never delays logout.
    unawaited(_signOutOfGoogle(ref.read(googleSignOutProvider)));
    await _signOutLocally();
  }

  static Future<void> _signOutOfGoogle(Future<void> Function() signOut) async {
    try {
      await signOut().timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('Google sign-out failed: ${e.runtimeType}');
    }
  }

  /// Reloads `/me` for the signed-in user, e.g. after accepting an invitation
  /// or verifying the email, which may have linked children
  /// (`childrenCount`). Best effort: a failure keeps the current state. The
  /// state is only replaced when the same user is still signed in.
  Future<void> refreshMe() async {
    final before = state.value;
    if (before is! SignedIn) return;
    try {
      final me = await _loadMe();
      final now = state.value;
      if (now is SignedIn && now.me.id == me.id) state = AsyncData(SignedIn(me));
    } catch (e) {
      debugPrint('Auth: cannot reload /me: $e');
    }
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
    state = const AsyncData(SignedOut(endedSession: true));
    await ref.read(sessionProvider).clear();
  }
}

/// Overridden in `main` with the loaded instance (and in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

/// The institution the user is working in (its id), persisted across runs and
/// cleared on logout. It is stored with the id of the user who chose it and is
/// only offered back to that same user: on a shared device another user must
/// never be sent to someone else's institution.
@Riverpod(keepAlive: true)
class CurrentInstitution extends _$CurrentInstitution {
  static const _key = 'current_institution_id';
  static const _userKey = 'current_institution_user';

  String? get _userId {
    final auth = ref.read(authControllerProvider).value;
    return auth is SignedIn ? auth.me.id : null;
  }

  @override
  String? build() {
    // Recomputed whenever the signed-in user changes (sign-in, restore, sign-out).
    ref.listen(authControllerProvider, (_, next) {
      state = _stored();
      if (next.value is SignedOut) unawaited(clear());
    });
    return _stored();
  }

  String? _stored() {
    final userId = _userId;
    final prefs = ref.read(sharedPreferencesProvider);
    final stored = prefs.getString(_key);
    if (stored == null || userId == null || prefs.getString(_userKey) != userId) return null;
    return stored;
  }

  Future<void> select(String institutionId) async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = institutionId;
    await prefs.setString(_key, institutionId);
    final userId = _userId;
    if (userId == null) {
      await prefs.remove(_userKey);
    } else {
      await prefs.setString(_userKey, userId);
    }
  }

  Future<void> clear() async {
    final prefs = ref.read(sharedPreferencesProvider);
    state = null;
    await prefs.remove(_key);
    await prefs.remove(_userKey);
  }
}
