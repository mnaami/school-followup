import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/config.dart';
import '../../../l10n/app_localizations.dart';

/// "Continue with Google". Renders nothing unless `GOOGLE_CLIENT_ID` is set.
class GoogleSignInSection extends ConsumerStatefulWidget {
  const GoogleSignInSection({super.key, required this.onError});

  /// Called with a user-facing message when Google sign-in or the exchange fails.
  final ValueChanged<String> onError;

  @override
  ConsumerState<GoogleSignInSection> createState() => _GoogleSignInSectionState();
}

class _GoogleSignInSectionState extends ConsumerState<GoogleSignInSection> {
  bool _busy = false;

  Future<void> _signIn() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await GoogleSignIn.instance.initialize(serverClientId: googleClientId);
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw StateError('no id token');
      await ref.read(authControllerProvider.notifier).google(idToken);
    } catch (_) {
      widget.onError(l.googleFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (googleClientId.isEmpty) return const SizedBox.shrink();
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
