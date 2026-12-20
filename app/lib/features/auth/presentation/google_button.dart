import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/config.dart';
import '../../../l10n/app_localizations.dart';
import 'google_web_button.dart' if (dart.library.js_interop) 'google_web_button_web.dart';

/// `GoogleSignIn.initialize` may be called only once per app run.
Future<void>? _initialization;

Future<void> _ensureInitialized() => _initialization ??= GoogleSignIn.instance.initialize(
      // The web signs in with the web client id; Android asks for an ID token
      // whose audience is that same web client id (the server client id).
      clientId: kIsWeb ? googleClientId : null,
      serverClientId: kIsWeb ? null : googleClientId,
    );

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
      await _ensureInitialized();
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
      await _ensureInitialized();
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Row(children: [
          const Expanded(child: Divider()),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(l.orDivider)),
          const Expanded(child: Divider()),
        ]),
        const SizedBox(height: 16),
        if (kIsWeb)
          Center(child: _busy ? const CircularProgressIndicator() : googleWebButton())
        else
          OutlinedButton.icon(
            key: const Key('google'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: _busy ? null : _signIn,
            icon: const Icon(Icons.account_circle_outlined),
            label: Text(l.signInWithGoogle),
          ),
      ],
    );
  }
}
