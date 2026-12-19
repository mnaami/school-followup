import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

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

/// A rating label as a chip: coloured when the level is known, neutral otherwise.
class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.label, this.level});

  final String label;
  final RatingLevelResponse? level;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = level == null
        ? scheme.outline
        : levelColor(level!.color, scheme.outline);
    final fill = level == null ? scheme.surfaceContainerHighest : color;
    final on = ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: level == null ? scheme.onSurface : on,
          ),
        ),
      ),
    );
  }
}
