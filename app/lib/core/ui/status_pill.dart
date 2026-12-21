import 'package:flutter/material.dart';

import 'tokens.dart';

enum PillTone { ok, warn, bad, muted }

/// Foreground / background of a [PillTone] in the palette [p].
(Color, Color) pillColors(AppPalette p, PillTone tone) => switch (tone) {
  PillTone.ok => (p.ok, p.okSoft),
  PillTone.warn => (p.warn, p.warnSoft),
  PillTone.bad => (p.bad, p.badSoft),
  PillTone.muted => (p.inkSoft, p.cardSoft),
};

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.tone});

  final String label;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = pillColors(context.colors, tone);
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
