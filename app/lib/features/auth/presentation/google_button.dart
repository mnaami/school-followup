import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/google_account.dart';
import '../../../core/config.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'google_web_button.dart' if (dart.library.js_interop) 'google_web_button_web.dart';

/// "Continue with Google". Renders nothing unless a Google client id is
/// configured (see [googleClientId]).
class GoogleSignInSection extends ConsumerStatefulWidget {
  const GoogleSignInSection({super.key, required this.onError});

  /// Called with a user-facing message when Google sign-in or the exchange fails.
  final ValueChanged<String> onError;

  @override
  ConsumerState<GoogleSignInSection> createState() => _GoogleSignInSectionState();
}

class _GoogleSignInSectionState extends ConsumerState<GoogleSignInSection> {
  bool _busy = false;
  bool _webReady = false;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _webEvents;

  @override
  void initState() {
    super.initState();
    if (kIsWeb && googleClientId.isNotEmpty) unawaited(_initWeb());
  }

  /// The web flow: Google's button signs in, the account arrives as an event.
  Future<void> _initWeb() async {
    try {
      await ensureGoogleInitialized();
      if (!mounted) return;
      _webEvents = GoogleSignIn.instance.authenticationEvents.listen(
        (event) {
          if (event is GoogleSignInAuthenticationEventSignIn) {
            unawaited(_exchange(event.user.authentication.idToken));
          }
        },
        onError: (Object _) => _fail(),
      );
      setState(() => _webReady = true);
    } catch (_) {
      // Google Identity Services did not load: no Google button.
    }
  }

  @override
  void dispose() {
    unawaited(_webEvents?.cancel());
    super.dispose();
  }

  void _fail() {
    if (mounted) widget.onError(AppLocalizations.of(context).googleFailed);
  }

  Future<void> _exchange(String? idToken) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (idToken == null) throw StateError('no id token');
      await ref.read(authControllerProvider.notifier).google(idToken);
    } catch (_) {
      _fail();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signIn() async {
    setState(() => _busy = true);
    String? idToken;
    try {
      await ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      idToken = account.authentication.idToken;
    } catch (_) {
      if (mounted) setState(() => _busy = false);
      _fail();
      return;
    }
    if (mounted) setState(() => _busy = false);
    await _exchange(idToken);
  }

  @override
  Widget build(BuildContext context) {
    if (googleClientId.isEmpty) return const SizedBox.shrink();
    if (kIsWeb && !_webReady) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.lg),
        Row(children: [
          const Expanded(child: Divider()),
          Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpace.md), child: Text(l.orDivider, style: AppType.small.copyWith(color: context.colors.inkMuted))),
          const Expanded(child: Divider()),
        ]),
        const SizedBox(height: AppSpace.lg),
        if (kIsWeb)
          Center(
            child: _busy
                ? const CircularProgressIndicator()
                // A new button when the theme changes: Google draws it once.
                : GoogleWebButtonFrame(
                    key: ValueKey(dark),
                    child: googleWebButton(l.localeName, dark: dark),
                  ),
          )
        else
          OutlinedButton.icon(
            key: const Key('google'),
            style: googleButtonStyle(Theme.of(context).brightness),
            onPressed: _busy ? null : _signIn,
            icon: const Icon(Icons.account_circle_outlined),
            label: Text(l.signInWithGoogle),
          ),
      ],
    );
  }
}

/// Google's own colors for its sign-in button (its branding guidelines): the
/// light button by day, the dark one at night. Not the app's tokens: Google
/// asks for these.
({Color fill, Color line, Color text}) googleButtonColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? (fill: const Color(0xFF131314), line: const Color(0xFF8E918F), text: const Color(0xFFE3E3E3))
    : (fill: const Color(0xFFFFFFFF), line: const Color(0xFF747775), text: const Color(0xFF1F1F1F));

/// The native «continue with Google» button in Google's colors.
ButtonStyle googleButtonStyle(Brightness brightness) {
  final c = googleButtonColors(brightness);
  return OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(AppSize.minTouch),
    backgroundColor: c.fill,
    foregroundColor: c.text,
    iconColor: c.text,
    side: BorderSide(color: c.line),
  );
}

/// Holds Google's web button. google_sign_in_web shows an English «Getting
/// ready» text until its SDK is ready, with no way to replace it: here that
/// text is transparent, so the placeholder is a blank space of the button's
/// height (no jump when the button appears). The button itself is an HTML
/// view, which the text style does not reach; its language is set with
/// its `locale` in google_web_button_web.dart.
class GoogleWebButtonFrame extends StatelessWidget {
  const GoogleWebButtonFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppSize.minTouch,
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: Colors.transparent),
      child: child,
    ),
  );
}
