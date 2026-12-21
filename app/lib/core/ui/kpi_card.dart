import 'package:flutter/material.dart';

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
                      style: AppType.bodySmall.copyWith(color: labelColor),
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
