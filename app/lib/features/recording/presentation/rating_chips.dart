import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/tokens.dart';

/// `#RRGGBB` from the rating scale, or [fallback] if it is malformed.
Color levelColor(String hex, Color fallback) {
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return hex.length == 7 && v != null ? Color(v).withAlpha(0xFF) : fallback;
}

/// One rating level: outlined in the level's colour, filled when [selected].
/// One tap sets it; tapping the selected chip again clears it. At least 48dp.
class RatingChip extends StatelessWidget {
  const RatingChip({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? AppColors.surface : AppColors.textPrimary;
    final shape = StadiumBorder(side: BorderSide(color: color, width: AppSize.chipBorder));
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap, // excludeSemantics drops the InkWell's action
      child: Material(
        color: selected ? color : scheme.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.minTouch, minWidth: AppSize.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSize.chipPadding),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[Icon(Icons.check, size: AppSize.chipCheck, color: onColor), const SizedBox(width: AppSpace.xs)],
                  Text(
                    label,
                    style: TextStyle(
                      color: selected ? onColor : scheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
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

/// The active rating scale as a row of [RatingChip]s (wrapping when narrow).
/// Each chip is keyed `'$keyPrefix-${level.id}'`.
class RatingChips extends StatelessWidget {
  const RatingChips({
    super.key,
    required this.levels,
    required this.selectedId,
    required this.keyPrefix,
    required this.semanticLabel,
    required this.onTap,
  });

  final List<RatingLevelResponse> levels;
  final String? selectedId;
  final String keyPrefix;
  final String Function(String levelLabel) semanticLabel;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final fallback = Theme.of(context).colorScheme.primary;
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final level in levels)
          RatingChip(
            key: Key('$keyPrefix-${level.id}'),
            label: level.labelAr,
            color: levelColor(level.color, fallback),
            selected: level.id == selectedId,
            semanticLabel: semanticLabel(level.labelAr),
            onTap: () => onTap(level.id),
          ),
      ],
    );
  }
}
