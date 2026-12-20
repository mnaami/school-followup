import 'package:flutter/material.dart';

import 'tokens.dart';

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
              style: AppType.titleMedium.copyWith(color: AppColors.textPrimary),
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
