import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'tokens.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.loading = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  /// The action is running: its button shows a spinner and ignores taps.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSize.stateIcon, color: AppColors.textMuted),
            const SizedBox(height: AppSpace.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppType.titleMedium.copyWith(color: AppColors.textPrimary),
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpace.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppType.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpace.lg),
              FilledButton(
                key: actionKey,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(AppSize.minTouch, AppSize.minTouch),
                ),
                onPressed: loading ? null : onAction,
                child: loading
                    ? Semantics(
                        label: actionLabel,
                        child: const SizedBox.square(
                          dimension: AppSize.iconSm,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Static grey blocks: no animation, so `pumpAndSettle` settles.
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.itemCount = 6,
    this.itemHeight = 64,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final double itemHeight;

  /// Inside a column or another scrolling list: as tall as its blocks.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      label: l.loading,
      container: true,
      child: ExcludeSemantics(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: shrinkWrap,
          padding: const EdgeInsets.all(AppSpace.lg),
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
          itemBuilder: (_, _) => Container(
            height: itemHeight,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadius.rowAll,
            ),
          ),
        ),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      key: const Key('loadError'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: AppSize.stateIcon,
              color: AppColors.bad,
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppType.bodyLarge.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpace.lg),
            FilledButton(
              key: const Key('retry'),
              onPressed: onRetry,
              child: Text(l.retry),
            ),
          ],
        ),
      ),
    );
  }
}

/// The row under a paged list while its next page loads.
class LoadingMoreRow extends StatelessWidget {
  const LoadingMoreRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      child: const Padding(
        padding: EdgeInsets.all(AppSpace.lg),
        child: Center(
          child: SizedBox.square(
            dimension: AppSize.iconSm,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
    );
  }
}
