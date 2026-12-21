import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_scaffold.dart';

enum _Status { working, done, failed }

/// Posts the emailed token once (the router only lets signed-in users here).
class VerifyEmailPage extends ConsumerStatefulWidget {
  const VerifyEmailPage({super.key, this.token});

  final String? token;

  @override
  ConsumerState<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends ConsumerState<VerifyEmailPage> {
  _Status _status = _Status.working;

  @override
  void initState() {
    super.initState();
    _verify(); // initState runs once per page instance, so the token is posted once
  }

  Future<void> _verify() async {
    final token = widget.token;
    if (token == null || token.isEmpty) {
      _status = _Status.failed;
      return;
    }
    var result = _Status.done;
    try {
      await ref.read(apiClientProvider).getAuthApi().verifyEmail(tokenRequest: TokenRequest((b) => b.token = token));
    } catch (_) {
      result = _Status.failed;
    }
    // A verified email may have claimed pending parent links: reload `me`
    // (its `childrenCount`). Best effort, never fails the page.
    if (result == _Status.done) await ref.read(authControllerProvider.notifier).refreshMe();
    if (mounted) setState(() => _status = result);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AuthScaffold(
      title: l.verifyEmailTitle,
      children: [
        switch (_status) {
          _Status.working => Column(children: [
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpace.lg),
              Text(l.verifyInProgress),
            ]),
          _Status.done => Text(l.verifyDone, key: const Key('verified')),
          _Status.failed => Text(l.verifyFailed, key: const Key('verifyFailed')),
        },
        if (_status != _Status.working) ...[
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSize.minTouch)),
            onPressed: () => context.go('/'),
            child: Text(l.continueAction),
          ),
        ],
      ],
    );
  }
}
