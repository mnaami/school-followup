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
    if (label != null && l.label == label) return l;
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
        : levelColor(level!.color, context.colors.cardSoft);
    final fill = known ?? context.colors.cardSoft;
    final fg = known == null
        ? context.colors.inkSoft
        : context.colors.onFill(fill);
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.xs,
        ),
        child: Text(label, style: AppType.tab.copyWith(fontWeight: FontWeight.w600, color: fg)),
      ),
    );
  }
}
