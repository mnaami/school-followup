import 'package:flutter/material.dart';

import 'tokens.dart';

/// A bottom bar with one full-width primary button. When [busy] a spinner
/// replaces the label (the semantics label stays) and taps are ignored.
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.buttonKey,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: AppElevation.raised,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: FilledButton(
              key: buttonKey,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSize.minTouch),
              ),
              onPressed: busy ? null : onPressed,
              child: busy
                  ? Semantics(
                      label: label,
                      child: const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Text(label),
            ),
          ),
        ),
      ),
    );
  }
}
