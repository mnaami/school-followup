import 'package:flutter/material.dart';

import '../theme.dart' show uiFontFamily;
import 'tokens.dart';

/// One choice of a row of filter or tab chips: filled accent when
/// [selected], an outlined surface chip otherwise. At least 48 dp to tap.
class SelectChip extends StatelessWidget {
  const SelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      backgroundColor: context.colors.card,
      selectedColor: context.colors.accent,
      side: BorderSide(color: selected ? context.colors.accent : context.colors.line),
      labelStyle: AppType.labelLarge.copyWith(
        // Chips do not inherit the theme's font; without it Arabic falls back.
        fontFamily: uiFontFamily,
        color: selected ? context.colors.onAccent : context.colors.ink,
      ),
      onSelected: (_) => onSelected(),
    );
  }
}
