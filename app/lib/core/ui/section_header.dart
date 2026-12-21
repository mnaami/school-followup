import 'package:flutter/material.dart';

import 'tokens.dart';

/// The quiet line above a section, with an optional link at its end.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppType.rowText.copyWith(color: context.colors.inkSoft),
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            key: actionKey,
            style: TextButton.styleFrom(
              minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
            ),
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}
