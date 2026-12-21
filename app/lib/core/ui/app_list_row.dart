import 'package:flutter/material.dart';

import 'initial_avatar.dart';
import 'tokens.dart';

/// A card-like row: leading (avatar by default), title/subtitle, trailing.
/// [subtitleWidget] replaces the plain [subtitle] (e.g. a progress bar);
/// [below] spans the whole row under it (e.g. a recording's entries).
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    this.avatarText,
    this.leading,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.trailing,
    this.below,
    this.subtitleMaxLines = 1,
    this.onTap,
  });

  final String? avatarText;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? trailing;
  final Widget? below;

  /// Lines the plain [subtitle] may take before it is cut.
  final int subtitleMaxLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lead =
        leading ?? (avatarText != null ? InitialAvatar(avatarText!) : null);
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.rowAll,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            child: _withBelow(
              Row(
                children: [
                  if (lead != null) ...[
                    lead,
                    const SizedBox(width: AppSpace.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.titleMedium.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (subtitleWidget != null)
                          subtitleWidget!
                        else if (subtitle != null)
                          Text(
                            subtitle!,
                            maxLines: subtitleMaxLines,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpace.md),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _withBelow(Widget row) => below == null
      ? row
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [row, below!],
        );
}
