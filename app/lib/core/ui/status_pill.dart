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

/// A small tag: a state's name in its own color pair.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.tone});

  final String label;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = pillColors(context.colors, tone);
    return DecoratedBox(
      decoration: ShapeDecoration(color: bg, shape: const RoundedRectangleBorder(borderRadius: AppRadius.tagAll)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.xs / 2,
        ),
        child: Text(
          label,
          style: AppType.bodySmall.copyWith(color: fg),
        ),
      ),
    );
  }
}
