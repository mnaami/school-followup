import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/tokens.dart';

void main() {
  test('bodyTextMeetsAA', () {
    final pairs = <String, (Color, Color)>{
      'textPrimary/surface': (AppColors.textPrimary, AppColors.surface),
      'textPrimary/background': (AppColors.textPrimary, AppColors.background),
      'textSecondary/surface': (AppColors.textSecondary, AppColors.surface),
      'textSecondary/background': (
        AppColors.textSecondary,
        AppColors.background,
      ),
      'textSecondary/surfaceMuted': (
        AppColors.textSecondary,
        AppColors.surfaceMuted,
      ),
      'textMuted/surface': (AppColors.textMuted, AppColors.surface),
      'white/primary': (Colors.white, AppColors.primary),
      'onPrimarySoft/primarySoft': (
        AppColors.onPrimarySoft,
        AppColors.primarySoft,
      ),
      'ok/okSoft': (AppColors.ok, AppColors.okSoft),
      'warn/warnSoft': (AppColors.warn, AppColors.warnSoft),
      'bad/badSoft': (AppColors.bad, AppColors.badSoft),
    };
    pairs.forEach((name, p) {
      expect(
        contrastRatio(p.$1, p.$2),
        greaterThanOrEqualTo(4.5),
        reason: name,
      );
    });
  });

  test('accentIsTheBrandTeal', () {
    expect(AppColors.accent, const Color(0xFF0D9488));
  });

  test('radiiMatchDirectionB', () {
    expect(AppRadius.card, 16);
    expect(AppRadius.row, 14);
    expect(AppRadius.pill, 999);
  });

  test('homeSizeTokens', () {
    expect(AppSize.iconSm, 20);
    expect(AppSize.headerLogo, 40);
    expect(AppSize.fabClearance, 96);
    expect(AppType.quranLabel.fontSize, 15);
    expect(AppType.quranLabel.height, 1.3);
  });

  test('progressSizeTokens', () {
    expect(AppSize.swatch, 16);
    expect(AppSize.errorBlock, 160);
    expect(AppSize.chipPadding, 14);
    expect(AppSize.chipBorder, 2);
    expect(AppSize.chipCheck, 18);
    expect(AppRadius.tile, 8);
    expect(AppRadius.swatch, 4);
  });
}
