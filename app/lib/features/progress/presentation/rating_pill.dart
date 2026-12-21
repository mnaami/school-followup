import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/tokens.dart';
import '../../recording/presentation/rating_chips.dart' show levelColor;

/// The level matching [id] or, failing that, [label].
RatingLevelResponse? findLevel(
  List<RatingLevelResponse> levels, {
  String? id,
  String? label,
}) {
  for (final l in levels) {
    if (id != null && l.id == id) return l;
  }
  for (final l in levels) {
    if (label != null && l.labelAr == label) return l;
  }
  return null;
}

/// A rating label shaped like a `StatusPill`, filled in the level's colour
/// when the level is known, muted otherwise.
class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.label, this.level});

  final String label;
  final RatingLevelResponse? level;

  @override
  Widget build(BuildContext context) {
    final known = level == null
        ? null
        : levelColor(level!.color, AppColors.surfaceMuted);
    final fill = known ?? AppColors.surfaceMuted;
    final fg = known == null
        ? AppColors.textSecondary
        : ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? AppColors.surface
        : AppColors.textPrimary;
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.xs,
        ),
        child: Text(label, style: AppType.labelMedium.copyWith(color: fg)),
      ),
    );
  }
}
