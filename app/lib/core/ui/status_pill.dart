import 'package:flutter/material.dart';

import 'tokens.dart';

enum PillTone { ok, warn, bad, muted }

/// Foreground / background of a [PillTone].
(Color, Color) pillColors(PillTone tone) => switch (tone) {
  PillTone.ok => (AppColors.ok, AppColors.okSoft),
  PillTone.warn => (AppColors.warn, AppColors.warnSoft),
  PillTone.bad => (AppColors.bad, AppColors.badSoft),
  PillTone.muted => (AppColors.textSecondary, AppColors.surfaceMuted),
};

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.tone});

  final String label;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = pillColors(tone);
    return DecoratedBox(
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.xs,
        ),
        child: Text(
          label,
          style: AppType.labelMedium.copyWith(color: fg),
        ),
      ),
    );
  }
}
