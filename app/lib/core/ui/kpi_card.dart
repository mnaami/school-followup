import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'tokens.dart';

enum KpiTone { up, down, neutral }

/// A label, a big value and an optional delta. [highlighted] swaps to the
/// accent background with the text color made for it.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.deltaTone = KpiTone.neutral,
    this.highlighted = false,
    this.icon,
    this.compactValue = false,
    this.onTap,
  });

  final String label;
  final String value;
  final String? delta;
  final KpiTone deltaTone;
  final bool highlighted;
  final IconData? icon;

  /// A value that is a short phrase, not a number: smaller, and it wraps.
  final bool compactValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? context.colors.onAccent : context.colors.ink;
    final labelColor = highlighted ? context.colors.onAccent : context.colors.inkSoft;
    final deltaColor = highlighted
        ? context.colors.onAccent
        : switch (deltaTone) {
            KpiTone.up => context.colors.ok,
            KpiTone.down => context.colors.bad,
            KpiTone.neutral => context.colors.inkSoft,
          };
    final arrow = switch (deltaTone) {
      KpiTone.up => '▲ ',
      KpiTone.down => '▼ ',
      KpiTone.neutral => '',
    };
    return Material(
      color: highlighted ? context.colors.accent : context.colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: highlighted
            ? BorderSide.none
            : context.colors.cardSide,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: labelColor),
                    const SizedBox(width: AppSpace.xs),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.rowText.copyWith(color: labelColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              if (compactValue)
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.titleLarge.copyWith(color: fg),
                )
              else
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: AppType.kpiValue.copyWith(color: fg),
                  ),
                ),
              if (delta != null) ...[
                const SizedBox(height: AppSpace.xs),
                Text(
                  '$arrow$delta',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.labelMedium.copyWith(color: deltaColor),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Three or four figures side by side on one card, for a home that has more to
/// say than its header. Where a word would not fit its column, the figures
/// stand two by two (or one by one) instead.
class KpiRow extends StatelessWidget {
  const KpiRow({super.key, required this.figures});

  final List<KpiFigure> figures;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Material(
      color: p.card,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll, side: p.cardSide),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final widest = _widestWord(context);
            final columns = [figures.length, 2].firstWhere(
              (n) => n <= figures.length && constraints.maxWidth / n >= widest,
              orElse: () => 1,
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < figures.length; i += columns)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var j = i; j < i + columns; j++)
                        Expanded(child: j < figures.length ? figures[j] : const SizedBox.shrink()),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The room the longest word of a label, or a whole value, needs.
  double _widestWord(BuildContext context) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    var widest = 0.0;
    void measure(String text, TextStyle style) {
      painter
        ..text = TextSpan(text: text, style: style)
        ..layout();
      if (painter.width > widest) widest = painter.width;
    }

    for (final f in figures) {
      measure(f.value, KpiFigure._valueStyle);
      if (f.delta != null) {
        measure(f.delta!, KpiFigure._deltaStyle);
        // The arrow before the number.
        if (f.deltaTone != KpiTone.neutral && painter.width + AppSize.iconSm > widest) {
          widest = painter.width + AppSize.iconSm;
        }
      }
      for (final word in f.label.split(' ')) {
        measure(word, KpiFigure._labelStyle);
      }
    }
    painter.dispose();
    return widest.ceilToDouble() + 2 * KpiFigure._side;
  }
}

/// One figure of a [KpiRow]: the value over its label, and the change since
/// the period before under them when there is one.
class KpiFigure extends StatelessWidget {
  const KpiFigure({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.deltaTone = KpiTone.neutral,
    this.onTap,
  });

  static const _valueStyle = AppType.barTitle;
  static const _labelStyle = AppType.rowText;
  static const _deltaStyle = AppType.small;
  static const _side = AppSpace.xs;

  final String label;
  final String value;
  final String? delta;
  final KpiTone deltaTone;
  final VoidCallback? onTap;


  /// The change: an arrow (the font has no ▲ ▼) and the number, in the
  /// tone's color; said in words.
  Widget _delta(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = switch (deltaTone) {
      KpiTone.up => context.colors.ok,
      KpiTone.down => context.colors.bad,
      KpiTone.neutral => context.colors.inkSoft,
    };
    return Semantics(
      label: switch (deltaTone) {
        KpiTone.up => l.kpiDeltaUp(delta!),
        KpiTone.down => l.kpiDeltaDown(delta!),
        KpiTone.neutral => delta!,
      },
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (deltaTone != KpiTone.neutral)
            Icon(
              deltaTone == KpiTone.up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              size: AppSize.iconSm,
              color: color,
            ),
          Text(delta!, style: _deltaStyle.copyWith(color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.minTouch),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: _side, vertical: AppSpace.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: _valueStyle.copyWith(color: context.colors.ink),
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: _labelStyle.copyWith(color: context.colors.inkSoft),
                ),
                if (delta != null) _delta(context),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
