import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'initial_avatar.dart';
import 'quick_action.dart';
import 'tokens.dart';
import 'unread_badge.dart';

/// The top of a home: who is signed in, the one number of the day and the
/// things to do at once. Without [figure] and [actions] it is only the person.
///
/// Its ground runs under the status bar, whose icons are light on it in both
/// themes. Make it the first child of a list without a top padding.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.name,
    this.subtitle,
    this.onTap,
    this.start,
    this.end,
    this.figure,
    this.figureLabel,
    this.actions = const [],
  }) : assert(figureLabel == null || figure != null, 'a label needs its figure');

  static const groundKey = Key('homeHeaderGround');
  static const pillKey = Key('homeHeaderPill');
  static const ruleKey = Key('homeHeaderRule');

  /// The person, whose first letter is on the disc, and a line under the name.
  final String name;
  final String? subtitle;

  /// What a tap on the pill opens; without it the pill has no arrow.
  final VoidCallback? onTap;

  /// One button on either side of the pill, as a rule a [HeaderIconButton].
  final Widget? start;
  final Widget? end;

  final String? figure;
  final String? figureLabel;

  /// Up to four.
  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    assert(actions.length <= 4, 'four actions fit side by side');
    final p = context.colors;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Only the status bar: the navigation bar is not over this ground.
      value: systemOverlayStyleOf(p).copyWith(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: DecoratedBox(
        key: groundKey,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            // Steeply down and a little to the right, as in the pictures.
            begin: const Alignment(-0.37, -1.29),
            end: const Alignment(0.37, 1.29),
            colors: [p.headerFrom, p.headerTo],
          ),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRadius.header)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            bottom: false,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSize.pageMaxWidth),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _top(context),
                      if (figure != null) ...[const SizedBox(height: AppSpace.xl), _number(p)],
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.xl),
                        CustomPaint(
                          key: ruleKey,
                          size: const Size.fromHeight(1),
                          painter: _DashedRule(p.headerLine),
                        ),
                        const SizedBox(height: AppSpace.lg),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [for (final a in actions) Expanded(child: a)],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _top(BuildContext context) {
    final pill = Center(heightFactor: 1, child: _pill(context.colors));
    if (start == null && end == null) return pill;
    // An empty side keeps its room, so the pill stays in the middle.
    Widget side(Widget? button) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: AppSize.minTouch),
      child: button ?? const SizedBox.shrink(),
    );
    return Row(
      children: [
        side(start),
        const SizedBox(width: AppSpace.sm),
        Expanded(child: pill),
        const SizedBox(width: AppSpace.sm),
        side(end),
      ],
    );
  }

  Widget _pill(AppPalette p) => Semantics(
    key: pillKey,
    container: true,
    button: onTap != null,
    child: Material(
      type: MaterialType.transparency,
      shape: StadiumBorder(side: BorderSide(color: p.headerLine)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        overlayColor: WidgetStatePropertyAll(p.onHeader.withValues(alpha: 0.12)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.headerPill),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpace.sm, AppSpace.xs, AppSpace.lg, AppSpace.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InitialAvatar(name),
                const SizedBox(width: AppSpace.md),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.rowTitle.copyWith(color: p.onHeader),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.small.copyWith(color: p.onHeaderSoft),
                        ),
                    ],
                  ),
                ),
                if (onTap != null) ...[
                  const SizedBox(width: AppSpace.sm),
                  Icon(Icons.chevron_right, size: AppSize.iconSm, color: p.onHeader),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _number(AppPalette p) => MergeSemantics(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(figure!, maxLines: 1, style: AppType.figure.copyWith(color: p.onHeader)),
        ),
        if (figureLabel != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            figureLabel!,
            textAlign: TextAlign.center,
            style: AppType.rowText.copyWith(color: p.onHeaderSoft),
          ),
        ],
      ],
    ),
  );
}

/// A button beside the pill of a [HomeHeader]. [label] is its tooltip and what
/// screen readers say, so it names the [unread] number too.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.unread = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final int unread;

  @override
  Widget build(BuildContext context) => IconButton(
    constraints: const BoxConstraints(minWidth: AppSize.minTouch, minHeight: AppSize.minTouch),
    color: context.colors.onHeader,
    tooltip: label,
    onPressed: onPressed,
    // A light disc with digits of the header's color: it reads on either end
    // of the gradient, where the bad red of other badges would not by day.
    icon: UnreadBadge(
      count: unread,
      backgroundColor: context.colors.onHeader,
      textColor: context.colors.headerFrom,
      child: Icon(icon),
    ),
  );
}

class _DashedRule extends CustomPainter {
  const _DashedRule(this.color);

  final Color color;

  static const _dash = 3.0;
  static const _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += _dash + _gap) {
      canvas.drawRect(Rect.fromLTWH(x, 0, x + _dash > size.width ? size.width - x : _dash, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRule old) => old.color != color;
}
