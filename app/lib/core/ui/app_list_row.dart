import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'grouped_card.dart';
import 'initial_avatar.dart';
import 'status_pill.dart';
import 'tokens.dart';

/// A row: leading (avatar by default), title/subtitle, trailing, chevron. It is
/// a card of its own, unless it stands in a [GroupedCard].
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
    this.chevron = false,
    this.below,
    this.subtitleMaxLines = 1,
    this.dense = false,
    this.titleColor,
    this.onTap,
  });

  final String? avatarText;
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget? trailing;

  /// The row opens another screen: an arrow at its end, after [trailing].
  final bool chevron;
  final Widget? below;

  /// Lines the plain [subtitle] may take before it is cut (one more with large
  /// text).
  final int subtitleMaxLines;

  /// Lower, for long lists that are worked through (recording a session): less
  /// padding, and no extra lines with large text.
  final bool dense;

  /// The title's color when it is not ink (sign-out in the bad color).
  final Color? titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final lead =
        leading ?? (avatarText != null ? InitialAvatar(avatarText!) : null);
    // With large text a line holds little: each text may take one more.
    final more = !dense && MediaQuery.textScalerOf(context).scale(1) > 1.15 ? 1 : 0;
    final gap = dense ? AppSpace.md : AppSpace.lg;
    final row = InkWell(
      onTap: onTap,
      overlayColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered)
            ? p.cardSoft
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: gap,
          vertical: dense ? AppSpace.sm : AppSpace.lg,
        ),
        child: _withBelow(
          trailing is StatusPill
              ? LayoutBuilder(
                  builder: (context, box) => _row(context, lead, gap, more, crowded: _crowded(context, box.maxWidth, lead != null, gap, more)),
                )
              : _row(context, lead, gap, more, crowded: false),
        ),
      ),
    );
    final content = onTap == null ? row : Semantics(button: true, child: row);
    if (GroupedCard.holds(context)) {
      return Material(type: MaterialType.transparency, child: content);
    }
    return Material(
      color: p.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardAll,
        side: p.cardSide,
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  /// The title and the lines under it, with the tag under them when
  /// [crowded].
  Widget _row(BuildContext context, Widget? lead, double gap, int more, {required bool crowded}) {
    final p = context.colors;
    return Row(
      children: [
        if (lead != null) ...[lead, SizedBox(width: gap)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1 + more,
                overflow: TextOverflow.ellipsis,
                style: AppType.rowTitle.copyWith(color: titleColor ?? p.ink),
              ),
              if (subtitleWidget != null)
                subtitleWidget!
              else if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: subtitleMaxLines + more,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.rowText.copyWith(color: p.inkSoft),
                ),
              if (crowded) ...[const SizedBox(height: AppSpace.xs), trailing!],
            ],
          ),
        ),
        if (trailing != null && !crowded) ...[
          const SizedBox(width: AppSpace.md),
          // A long tag breaks its line rather than leave nothing of the
          // title. Controls keep the width they need.
          if (trailing is StatusPill)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width / 2),
              child: trailing,
            )
          else
            trailing!,
        ],
        if (chevron) ...[
          const SizedBox(width: AppSpace.sm),
          // Mirrored by direction: the icon does so itself.
          Icon(Icons.chevron_right, color: p.inkMuted),
        ],
      ],
    );
  }

  /// Whether the title or the lines under it would be cut beside the tag:
  /// then the tag goes under them, rather than cut what they say.
  bool _crowded(BuildContext context, double width, bool hasLead, double gap, int more) {
    final pill = trailing! as StatusPill;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);
    // As `Text` does: over the inherited style (letter spacing, …).
    final inherited = DefaultTextStyle.of(context).style;
    TextPainter paint(String text, TextStyle style, {int? maxLines, double room = double.infinity}) => TextPainter(
      text: TextSpan(text: text, style: inherited.merge(style)),
      textDirection: direction,
      textScaler: scaler,
      locale: locale,
      maxLines: maxLines,
      ellipsis: maxLines == null ? null : '…',
    )..layout(maxWidth: room);
    final label = paint(pill.label, AppType.small);
    final tag = math.min(label.width + 2 * AppSpace.sm, MediaQuery.sizeOf(context).width / 2);
    label.dispose();
    final room =
        width -
        (hasLead ? AppSize.avatar + gap : 0) -
        AppSpace.md -
        tag -
        (chevron ? AppSpace.sm + (IconTheme.of(context).size ?? AppSize.minTouch / 2) : 0);
    if (room <= 0) return true;
    final lines = [
      paint(title, AppType.rowTitle, maxLines: 1 + more, room: room),
      if (subtitleWidget == null && subtitle != null)
        paint(subtitle!, AppType.rowText, maxLines: subtitleMaxLines + more, room: room),
    ];
    final cut = lines.any((l) => l.didExceedMaxLines);
    for (final l in lines) {
      l.dispose();
    }
    return cut;
  }

  Widget _withBelow(Widget row) => below == null
      ? row
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [row, below!],
        );
}
