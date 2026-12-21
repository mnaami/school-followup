import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/l10n/language_picker.dart';
import '../../../core/ui/problem_mapper.dart';
import '../../../core/ui/submit_button.dart';
import '../../../core/ui/validators.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_scaffold.dart';
import 'google_button.dart';
import 'google_web_button.dart' if (dart.library.js_interop) 'google_web_button_web.dart';
import 'password_field.dart';

/// Appends the page to return to after signing in, when there is one.
String withFrom(String path, String? from) =>
    from == null ? path : '$path?from=${Uri.encodeComponent(from)}';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.from});

  final String? from;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  FormErrors _errors = const FormErrors();

  @override
  void dispose() {
    _email.dispose();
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
      await ref.read(authControllerProvider.notifier).login(_email.text.trim(), _password.text);
      // The router's redirect takes over once the auth state flips.
    } catch (e) {
      if (!mounted) return;
      setState(() => _errors = mapProblem(e, l, byStatus: {401: l.invalidCredentials}));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AuthScaffold(
      title: l.loginTitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                validator: (v) => validateRequired(l, v),
                decoration: InputDecoration(
                  labelText: l.emailLabel,
                  errorText: _errors.fields['email'],
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              PasswordField(
                key: const Key('password'),
                controller: _password,
                label: l.passwordLabel,
                validator: (v) => validateRequired(l, v),
                errorText: _errors.fields['password'],
                textInputAction: TextInputAction.done,
                onSubmitted: _submit,
              ),
              const SizedBox(height: AppSpace.lg),
              FormErrorText(_errors.general),
              SubmitButton(key: const Key('submit'), label: l.loginAction, loading: _busy, onPressed: _submit),
            ],
          ),
        ),
        GoogleSignInSection(onError: (m) => setState(() => _errors = FormErrors(general: m))),
        const SizedBox(height: AppSpace.sm),
        TextButton(
          onPressed: () => context.push('/forgot'),
          child: Text(l.forgotLink),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.noAccountPrompt),
            TextButton(
              key: const Key('toRegister'),
              onPressed: () => context.go(withFrom('/register', widget.from)),
              child: Text(l.registerTitle),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        const LanguagePicker(onSaved: reloadGoogleLanguage),
      ],
    );
  }
}
