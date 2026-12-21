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
import 'password_field.dart';

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key, this.token});

  final String? token;

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  bool _done = false;
  FormErrors _errors = const FormErrors();

  @override
  void dispose() {
    _password.dispose();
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
      await ref.read(apiClientProvider).getAuthApi().resetPassword(
            resetPasswordRequest: ResetPasswordRequest((b) => b
              ..token = widget.token
              ..newPassword = _password.text),
          );
      if (mounted) setState(() => _done = true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errors = mapProblem(e, l, byStatus: {400: l.resetInvalidToken, 404: l.resetInvalidToken}));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final token = widget.token;
    return AuthScaffold(
      title: l.resetPasswordTitle,
      children: [
        if (token == null || token.isEmpty) ...[
          Text(l.resetInvalidToken),
          TextButton(onPressed: () => context.go('/forgot'), child: Text(l.forgotTitle)),
        ] else if (_done) ...[
          Text(l.resetDone, key: const Key('done')),
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(AppSize.minTouch)),
            onPressed: () => context.go('/login'),
            child: Text(l.loginAction),
          ),
        ] else
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PasswordField(
                  key: const Key('password'),
                  controller: _password,
                  label: l.newPasswordLabel,
                  validator: (v) => validateNewPassword(l, v),
                  errorText: _errors.fields['newPassword'],
                  textInputAction: TextInputAction.done,
                  onSubmitted: _submit,
                ),
                const SizedBox(height: AppSpace.lg),
                FormErrorText(_errors.general),
                SubmitButton(key: const Key('submit'), label: l.resetAction, loading: _busy, onPressed: _submit),
              ],
            ),
          ),
      ],
    );
  }
}
