import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/app_localizations.dart';
import 'tokens.dart';

enum AppLogoVariant { onLight, onTeal }

/// The mihrab mark. Below 40 px it reduces to the arch and one bar so it stays
/// legible. Always drawn left-to-right (the bars rise as designed), never
/// mirrored by the surrounding RTL layout.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 48,
    this.variant = AppLogoVariant.onLight,
  });

  final double size;
  final AppLogoVariant variant;

  static const _smallThreshold = 40.0;

  String get _asset {
    final onTeal = variant == AppLogoVariant.onTeal;
    if (size < _smallThreshold) {
      return onTeal
          ? 'assets/brand/mark_small.svg'
          : 'assets/brand/mark_small_light.svg';
    }
    return onTeal ? 'assets/brand/mark_on_teal.svg' : 'assets/brand/mark.svg';
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).appTitle,
      image: true,
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: SvgPicture.asset(_asset, width: size, height: size),
        ),
      ),
    );
  }
}

/// Logo on a deep teal tile, with the app name and (optionally) the tagline.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.showTagline = true,
    this.variant = AppLogoVariant.onLight,
  });

  final bool showTagline;
  final AppLogoVariant variant;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final onTeal = variant == AppLogoVariant.onTeal;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.colors.headerFrom,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const AppLogo(size: 40, variant: AppLogoVariant.onTeal),
        ),
        const SizedBox(width: AppSpace.md),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.appTitle,
              style: text.titleLarge?.copyWith(
                color: onTeal ? context.colors.onHeader : context.colors.ink,
              ),
            ),
            if (showTagline)
              Text(
                l.appTagline,
                style: text.bodySmall?.copyWith(
                  color: onTeal ? context.colors.onHeaderSoft : context.colors.inkSoft,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Full-screen teal splash, shown while the session restores.
class BrandSplash extends StatelessWidget {
  const BrandSplash({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ColoredBox(
      color: context.colors.brand,
      child: SizedBox.expand(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLogo(size: 96, variant: AppLogoVariant.onTeal),
            const SizedBox(height: AppSpace.lg),
            Text(
              l.appTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: context.colors.onHeader,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
