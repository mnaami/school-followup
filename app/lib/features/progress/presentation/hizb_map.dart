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
    final colors = context.colors;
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
                for (final h in sorted) _HizbCell(hizb: h),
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
              color: hizbFill(colors, 1),
              label: l.legendMemorized,
            ),
            _Legend(
              swatchKey: const Key('legend-partial'),
              color: hizbFill(colors, 0.5),
              label: l.legendPartial,
            ),
            _Legend(
              swatchKey: const Key('legend-revision'),
              color: hizbFill(colors, 0),
              label: l.legendRevision,
              border: colors.warnStrong,
              borderWidth: _revisionBorder,
            ),
            _Legend(
              swatchKey: const Key('legend-none'),
              color: hizbFill(colors, 0),
              label: l.legendNone,
              border: colors.line,
            ),
          ],
        ),
      ],
    );
  }
}

/// The outline of a hizb that needs revision (cells and legend alike).
const _revisionBorder = 2.0;

/// Neutral when nothing is memorized, solid accent when all, in between an
/// accent whose opacity follows the fraction (less by night, where light text
/// has to stay readable on it).
Color hizbFill(AppPalette p, double fraction) {
  if (fraction >= 1) return p.accent;
  if (fraction <= 0) return p.cardSoft;
  return p.accent.withValues(alpha: 0.2 + (p.isNight ? 0.3 : 0.6) * fraction);
}

class _HizbCell extends StatelessWidget {
  const _HizbCell({required this.hizb});

  final HizbDto hizb;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = context.colors;
    final fill = hizbFill(colors, hizb.memorizedFraction);
    // Pick the text colour from the fill as actually seen over the surface.
    final seen = Color.alphaBlend(fill, colors.card);
    final textColor = colors.onFill(seen);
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
                        color: colors.warnStrong,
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
      builder: (context) => SafeArea(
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
                  color: context.colors.ink,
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
        style: AppType.bodySmall.copyWith(color: context.colors.inkSoft),
      ),
    ],
  );
}
