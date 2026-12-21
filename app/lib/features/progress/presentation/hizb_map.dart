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
        Material(
          color: colors.card,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll, side: colors.cardSide),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, c) {
                    final columns = c.maxWidth >= 600 ? 10 : 6;
                    return GridView.count(
                      // Not the status bar's inset: the grid does not scroll.
                      padding: EdgeInsets.zero,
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
                      mark: true,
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
            ),
          ),
        ),
      ],
    );
  }
}

/// The outline of a hizb that needs revision (cells and legend alike).
const _revisionBorder = 2.0;

/// The revision mark in a cell; the legend's fills its swatch.
const _markSize = 12.0;

/// Neutral when nothing is memorized, solid accent when all, in between an
/// accent whose opacity follows the fraction: from the first eighth on it
/// stands apart from an empty cell (1.5:1), short of full it stands apart from
/// a full one (2:1), and its number reads (4.5:1).
Color hizbFill(AppPalette p, double fraction) {
  if (fraction >= 1) return p.accent;
  if (fraction <= 0) return p.cardSoft;
  return p.isNight
      ? p.accent.withValues(alpha: 0.25 + 0.3 * fraction)
      : p.accent.withValues(alpha: 0.33 + 0.27 * fraction);
}

/// The sign of a hizb that needs revision besides its outline, so that a
/// memorized one that needs revision is not told by color alone.
const hizbRevisionIcon = Icons.refresh;

class _RevisionMark extends StatelessWidget {
  const _RevisionMark({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(hizbRevisionIcon, size: size, color: color);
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
        key: Key('hizbCell-${hizb.number}'),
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
                style: AppType.label.copyWith(color: textColor),
              ),
            ),
          ),
          if (hizb.needsRevision)
            // Just inside the revision outline, which every such cell has.
            PositionedDirectional(
              top: _revisionBorder,
              end: _revisionBorder,
              child: _RevisionMark(color: textColor, size: _markSize),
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
                style: AppType.rowTitleStrong.copyWith(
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
    this.mark = false,
  });

  final Key swatchKey;
  final Color color;
  final String label;
  final Color? border;
  final double borderWidth;

  /// Drawn with the revision mark, as such cells are.
  final bool mark;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        key: swatchKey,
        width: AppSize.swatch,
        height: AppSize.swatch,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadius.swatchAll,
          border: border == null
              ? null
              : Border.all(color: border!, width: borderWidth),
        ),
        child: mark
            ? _RevisionMark(
                color: context.colors.onFill(Color.alphaBlend(color, context.colors.card)),
                size: AppSize.swatch - 2 * borderWidth,
              )
            : null,
      ),
      const SizedBox(width: AppSpace.xs),
      Text(label, style: AppType.small.copyWith(color: context.colors.inkSoft)),
    ],
  );
}
