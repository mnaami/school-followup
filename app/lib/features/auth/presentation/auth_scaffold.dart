import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/ui/app_logo.dart';
import '../../../core/theme.dart' show systemOverlayStyleOf;
import '../../../core/ui/tokens.dart';

/// Frame shared by the auth screens: the brand lockup on the header's
/// gradient, a band anchored at the top (full-bleed, under the status bar),
/// then the page's content in a bordered, width-limited card right under it.
/// Scrolls.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final p = context.colors;
    return Scaffold(
      backgroundColor: p.page,
      // The band runs under the status bar: only the sides and bottom are
      // kept safe here, the band pads its own top.
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Light status bar icons over the band, as over the home header.
              AnnotatedRegion<SystemUiOverlayStyle>(
                value: systemOverlayStyleOf(p).copyWith(
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                ),
                child: Container(
                  key: const Key('authBrandBand'),
                  padding: EdgeInsets.fromLTRB(AppSpace.lg, top + AppSpace.xl, AppSpace.lg, AppSpace.xl),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: const Alignment(-0.37, -1.29),
                      end: const Alignment(0.37, 1.29),
                      colors: [p.headerFrom, p.headerTo],
                    ),
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.header)),
                  ),
                  child: const Center(child: BrandLockup(variant: AppLogoVariant.onTeal)),
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppSize.authCardMaxWidth),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    child: Container(
                      key: const Key('authCard'),
                      padding: const EdgeInsets.all(AppSpace.lg),
                      decoration: BoxDecoration(
                        color: p.card,
                        borderRadius: AppRadius.cardAll,
                        border: Border.fromBorderSide(p.cardSide),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(title, style: AppType.barTitle.copyWith(color: p.ink)),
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
        style: AppType.rowText.copyWith(color: context.colors.bad),
      ),
    );
  }
}
