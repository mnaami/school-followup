import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api.dart';
import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/validators.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_scaffold.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;
  bool _sent = false;
  FormErrors _errors = const FormErrors();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _errors = const FormErrors();
    });
    try {
      await ref
          .read(apiClientProvider)
          .getAuthApi()
          .forgotPassword(forgotPasswordRequest: ForgotPasswordRequest((b) => b.email = _email.text.trim()));
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errors = mapProblem(e, l));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AuthScaffold(
      title: l.forgotTitle,
      children: [
        if (_sent) ...[
          Text(l.forgotSent, key: const Key('sent')),
          const SizedBox(height: AppSpace.lg),
          TextButton(onPressed: () => context.go('/login'), child: Text(l.backToLogin)),
        ] else
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.forgotIntro),
                const SizedBox(height: AppSpace.lg),
                TextFormField(
                  key: const Key('email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) => validateEmail(l, v),
                  decoration: InputDecoration(
                    labelText: l.emailLabel,
                    errorText: _errors.fields['email'],
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                FormErrorText(_errors.general),
                SubmitButton(key: const Key('submit'), label: l.forgotSend, loading: _busy, onPressed: _submit),
                TextButton(onPressed: () => context.go('/login'), child: Text(l.backToLogin)),
              ],
            ),
          ),
      ],
    );
  }
}
