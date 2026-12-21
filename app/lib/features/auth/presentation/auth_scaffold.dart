import 'package:flutter/material.dart';

import '../../../core/ui/app_logo.dart';
import '../../../core/ui/tokens.dart';

/// Frame shared by the auth screens: the brand lockup on a soft teal band,
/// then the page's content in a bordered card. Scrolls, width-limited.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  static const _maxWidth = 420.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpace.xl,
                      horizontal: AppSpace.lg,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(AppRadius.card),
                      ),
                    ),
                    child: const Center(child: BrandLockup()),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.cardAll,
                        border: Border.fromBorderSide(
                          BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(height: AppSpace.lg),
                          ...children,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
