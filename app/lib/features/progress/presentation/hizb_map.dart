import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../../core/ui/format_percent.dart';
import '../../../l10n/app_localizations.dart';

const hizbRevisionColor = Color(0xFFEF6C00);

/// 60 hizb cells, hizb 1 at the start (right in RTL), coloured by status.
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
        Text(l.hizbMapTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, c) {
            final columns = c.maxWidth >= 600 ? 10 : 6;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final h in sorted) _HizbCell(hizb: h, scheme: scheme),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _Legend(color: scheme.primary, label: l.legendMemorized),
            _Legend(color: hizbFill(scheme, 0.5), label: l.legendPartial),
            _Legend(
              color: hizbFill(scheme, 0),
              label: l.legendNone,
              border: scheme.outlineVariant,
            ),
            _Legend(
              color: Colors.transparent,
              label: l.legendRevision,
              border: hizbRevisionColor,
              width: 2,
            ),
          ],
        ),
      ],
    );
  }
}

/// Neutral when nothing is memorized, solid primary when all, in between a
/// primary whose opacity follows the fraction.
Color hizbFill(ColorScheme scheme, double fraction) {
  if (fraction >= 1) return scheme.primary;
  if (fraction <= 0) return scheme.surfaceContainerHighest;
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
    final solid = hizb.memorizedFraction >= 1;
    final percent = formatPercent(hizb.memorizedFraction);
    final label =
        '${l.hizbCellLabel(hizb.number)}، $percent'
        '${hizb.needsRevision ? '، ${l.hizbNeedsRevisionNote}' : ''}';
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: () => _show(context),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _show(context),
        child: Container(
          key: Key('hizb-${hizb.number}'),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(8),
            border: hizb.needsRevision
                ? Border.all(color: hizbRevisionColor, width: 2)
                : null,
          ),
          child: Text(
            '${hizb.number}',
            style: TextStyle(
              color: solid ? scheme.onPrimary : scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _show(BuildContext context) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.hizbInfo(hizb.number, formatPercent(hizb.memorizedFraction)),
                key: const Key('hizbInfo'),
                style: Theme.of(context).textTheme.titleMedium,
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
    required this.color,
    required this.label,
    this.border,
    this.width = 1,
  });

  final Color color;
  final String label;
  final Color? border;
  final double width;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
          border: border == null
              ? null
              : Border.all(color: border!, width: width),
        ),
      ),
      const SizedBox(width: 4),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
