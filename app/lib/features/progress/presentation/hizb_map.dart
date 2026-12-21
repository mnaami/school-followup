import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/format_percent.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// 60 hizb cells, hizb 1 at the start (right in RTL), coloured by status,
/// with a legend drawn like the cells.
class HizbMap extends StatelessWidget {
  const HizbMap({super.key, required this.hizbs});

  final List<HizbDto> hizbs;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final sorted = [...hizbs]..sort((a, b) => a.number.compareTo(b.number));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l.hizbMapTitle),
        const SizedBox(height: AppSpace.sm),
        LayoutBuilder(
          builder: (context, c) {
            final columns = c.maxWidth >= 600 ? 10 : 6;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpace.sm,
              crossAxisSpacing: AppSpace.sm,
              children: [
                for (final h in sorted) _HizbCell(hizb: h, scheme: scheme),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.sm),
        Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.xs,
          children: [
            _Legend(
              swatchKey: const Key('legend-memorized'),
              color: hizbFill(scheme, 1),
              label: l.legendMemorized,
            ),
            _Legend(
              swatchKey: const Key('legend-partial'),
              color: hizbFill(scheme, 0.5),
              label: l.legendPartial,
            ),
            _Legend(
              swatchKey: const Key('legend-revision'),
              color: hizbFill(scheme, 0),
              label: l.legendRevision,
              border: AppColors.warnStrong,
              borderWidth: _revisionBorder,
            ),
            _Legend(
              swatchKey: const Key('legend-none'),
              color: hizbFill(scheme, 0),
              label: l.legendNone,
              border: AppColors.border,
            ),
          ],
        ),
      ],
    );
  }
}

/// The outline of a hizb that needs revision (cells and legend alike).
const _revisionBorder = 2.0;

/// Neutral when nothing is memorized, solid primary when all, in between a
/// primary whose opacity follows the fraction.
Color hizbFill(ColorScheme scheme, double fraction) {
  if (fraction >= 1) return scheme.primary;
  if (fraction <= 0) return AppColors.surfaceMuted;
  return scheme.primary.withValues(alpha: 0.2 + 0.6 * fraction);
}

class _HizbCell extends StatelessWidget {
  const _HizbCell({required this.hizb, required this.scheme});

  final HizbDto hizb;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fill = hizbFill(scheme, hizb.memorizedFraction);
    // Pick the text colour from the fill as actually seen over the surface.
    final seen = Color.alphaBlend(fill, AppColors.surface);
    final textColor =
        ThemeData.estimateBrightnessForColor(seen) == Brightness.dark
        ? AppColors.surface
        : AppColors.textPrimary;
    final percent = formatPercent(hizb.memorizedFraction, l);
    final label = hizb.needsRevision
        ? l.hizbCellSemanticsRevision(
            l.hizbCellLabel(hizb.number),
            percent,
            l.hizbNeedsRevisionNote,
          )
        : l.hizbCellSemantics(l.hizbCellLabel(hizb.number), percent);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: () => _show(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              key: Key('hizb-${hizb.number}'),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: AppRadius.tileAll,
                border: hizb.needsRevision
                    ? Border.all(
                        color: AppColors.warnStrong,
                        width: _revisionBorder,
                      )
                    : null,
              ),
              child: Text(
                '${hizb.number}',
                style: AppType.labelLarge.copyWith(color: textColor),
              ),
            ),
          ),
          // Above the painted fill so the splash is visible.
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: AppRadius.tileAll,
                onTap: () => _show(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _show(BuildContext context) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.hizbInfo(
                  hizb.number,
                  formatPercent(hizb.memorizedFraction, l),
                ),
                key: const Key('hizbInfo'),
                style: AppType.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              if (hizb.needsRevision) Text(l.hizbNeedsRevisionNote),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.swatchKey,
    required this.color,
    required this.label,
    this.border,
    this.borderWidth = 1,
  });

  final Key swatchKey;
  final Color color;
  final String label;
  final Color? border;
  final double borderWidth;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        key: swatchKey,
        width: AppSize.swatch,
        height: AppSize.swatch,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadius.swatchAll,
          border: border == null
              ? null
              : Border.all(color: border!, width: borderWidth),
        ),
      ),
      const SizedBox(width: AppSpace.xs),
      Text(
        label,
        style: AppType.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );
}
