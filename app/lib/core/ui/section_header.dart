import 'package:flutter/material.dart';

import 'tokens.dart';

/// The quiet line above a section, with an optional link at its end.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  final String title;

  /// A second, smaller line under [title] (e.g. today's date).
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: AppType.rowText.copyWith(color: context.colors.inkSoft),
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: AppType.small.copyWith(color: context.colors.inkSoft),
                ),
            ],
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
