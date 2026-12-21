import 'package:flutter/material.dart';

import 'tokens.dart';

enum KpiTone { up, down, neutral }

/// A label, a big value and an optional delta. [highlighted] swaps to the
/// primary background with white text.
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
    final fg = highlighted ? Colors.white : AppColors.textPrimary;
    final labelColor = highlighted ? Colors.white : AppColors.textSecondary;
    final deltaColor = highlighted
        ? Colors.white
        : switch (deltaTone) {
            KpiTone.up => AppColors.ok,
            KpiTone.down => AppColors.bad,
            KpiTone.neutral => AppColors.textSecondary,
          };
    final arrow = switch (deltaTone) {
      KpiTone.up => '▲ ',
      KpiTone.down => '▼ ',
      KpiTone.neutral => '',
    };
    return Material(
      color: highlighted ? AppColors.primary : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: highlighted
            ? BorderSide.none
            : const BorderSide(color: AppColors.border),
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
