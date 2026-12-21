import 'package:flutter/material.dart';

import '../../../core/ui/app_logo.dart';
import '../../../core/ui/tokens.dart';

/// Frame shared by the auth screens: the brand lockup on a soft teal band
/// anchored at the top (full-bleed, under the status bar), then the page's
/// content in a bordered, width-limited card right under it. Scrolls.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: AppColors.background,
      // The band runs under the status bar: only the sides and bottom are
      // kept safe here, the band pads its own top.
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const Key('authBrandBand'),
                padding: EdgeInsets.fromLTRB(AppSpace.lg, top + AppSpace.xl, AppSpace.lg, AppSpace.xl),
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppRadius.card)),
                ),
                child: const Center(child: BrandLockup()),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppSize.authCardMaxWidth),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Container(
                      key: const Key('authCard'),
                      padding: const EdgeInsets.all(AppSpace.lg),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.cardAll,
                        border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
                          ),
                          const SizedBox(height: AppSpace.lg),
                          ...children,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A form-level error line (not tied to one field).
class FormErrorText extends StatelessWidget {
  const FormErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Text(
        message!,
        key: const Key('formError'),
        style: AppType.bodyMedium.copyWith(color: AppColors.bad),
      ),
    );
  }
}
