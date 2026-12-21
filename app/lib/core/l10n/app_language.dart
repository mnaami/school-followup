import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../api.dart';
import '../auth/auth_controller.dart';
import '../outbox/outbox_providers.dart' show connectivityChangesProvider;
import 'document_language.dart';

/// Everyone's language until they choose another, whatever the device's is.
const defaultLanguage = Locale('ar');

/// The language codes the app has texts for: one per ARB file.
List<Locale> get appLanguages => AppLocalizations.supportedLocales;

Locale? _supported(String? code) {
  for (final l in appLanguages) {
    if (l.languageCode == code) return l;
  }
  return null;
}

/// The app's language: kept on the device and saved to the user's account.
///
/// A choice is *pending* until the account has it. It is stored with the id of
/// the user who made it (empty when signed out: the pick on the login screen
/// goes to whoever signs in next), so on a shared device one user's choice
/// never reaches another's account.
class AppLanguageController extends Notifier<Locale> {
  /// Read by the script in `web/index.html` too (Google's button).
  static const _key = 'app_language';
  static const _pendingKey = 'app_language_pending_user';

  bool _saving = false;

  @override
  Locale build() => _supported(ref.read(sharedPreferencesProvider).getString(_key)) ?? defaultLanguage;

  String? get _userId {
    final auth = ref.read(authControllerProvider).value;
    return auth is SignedIn ? auth.me.id : null;
  }

  /// The user's own choice: applied at once, saved to the account when possible.
  Future<void> choose(Locale language) async {
    // Signed out, picking the current language counts too: it is what the next
    // user to sign in asked for, whatever their account says.
    if (language == state && _userId != null) return;
    final prefs = ref.read(sharedPreferencesProvider);
    state = language;
    await prefs.setString(_key, language.languageCode);
    await prefs.setString(_pendingKey, _userId ?? '');
    await savePending();
  }

  /// A user signed in: their pending choice wins, else their account's language.
  Future<void> onSignedIn(MeDto me) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final owner = prefs.getString(_pendingKey);
    if (owner == '' || owner == me.id) {
      // From here on the choice is this user's, whoever signs in next.
      await prefs.setString(_pendingKey, me.id);
      return savePending();
    }
    final language = _supported(me.locale);
    if (language != null) state = language;
    if (owner != null) await prefs.remove(_pendingKey);
    await prefs.setString(_key, state.languageCode);
  }

  /// Saves a pending choice to the account. A failure keeps it pending; it is
  /// tried again when the connection returns and at the next start.
  Future<void> savePending() async {
    if (_saving) return; // the loop below sees the newer choice or user
    _saving = true;
    final prefs = ref.read(sharedPreferencesProvider);
    try {
      while (true) {
        final userId = _userId;
        if (userId == null || prefs.getString(_pendingKey) != userId) return;
        final sent = state;
        var failed = false;
        try {
          await ref
              .read(apiClientProvider)
              .getAuthApi()
              .setMyLocale(localeRequest: LocaleRequest((b) => b.locale = sent.languageCode));
        } catch (e) {
          debugPrint('Language: cannot save to the account now: ${e.runtimeType}');
          failed = true;
        }
        // Another choice or another user came in meanwhile: theirs is next.
        if (state != sent || _userId != userId) continue;
        if (!failed && prefs.getString(_pendingKey) == userId) await prefs.remove(_pendingKey);
        return;
      }
    } finally {
      _saving = false;
    }
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageController, Locale>(AppLanguageController.new);

/// Keeps the account, the web page and the app's language together. Listened
/// to once from `main`.
final languageSyncProvider = Provider<void>((ref) {
  AppLanguageController language() => ref.read(appLanguageProvider.notifier);

  ref.listen(appLanguageProvider, (_, next) => setDocumentLanguage(next.languageCode), fireImmediately: true);

  // Only a change of user counts: a reload of the same user's `/me` may still
  // carry the language from before their latest choice.
  String? userId;
  void follow(AuthState? auth) {
    if (auth is SignedOut) userId = null;
    if (auth is SignedIn && auth.me.id != userId) {
      userId = auth.me.id;
      unawaited(language().onSignedIn(auth.me));
    }
  }

  ref.listen(authControllerProvider, (_, next) => follow(next.value));
  // Already signed in: not now, a provider may not change another while it is built.
  unawaited(Future.microtask(() {
    if (ref.mounted) follow(ref.read(authControllerProvider).value);
  }));

  final sub = ref.watch(connectivityChangesProvider).listen(
    (results) {
      if (results.any((r) => r != ConnectivityResult.none)) unawaited(language().savePending());
    },
    onError: (Object e) => debugPrint('Language: connectivity stream failed: $e'),
  );
  ref.onDispose(sub.cancel);
});
