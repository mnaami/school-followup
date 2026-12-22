import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_back_button.dart';
import 'page_width.dart';
import 'tokens.dart';

/// A page whose large title shrinks into the bar as its content scrolls.
///
/// Give it [children] for a plain list with the screen margins, or [slivers]
/// (which bring their own). It works in the tab shell and, with [back], as a
/// page of its own; on a wide screen the whole column is as wide as `PageWidth`.
class LargeTitlePage extends StatelessWidget {
  const LargeTitlePage({
    super.key,
    required this.title,
    this.subtitle,
    this.back = false,
    this.actions = const [],
    this.children,
    this.slivers,
    this.onRefresh,
    this.controller,
    this.bottomPadding = AppSpace.lg,
    this.floatingActionButton,
    this.bottomNavigationBar,
  }) : assert((children == null) != (slivers == null), 'children or slivers');

  /// How many times a title was laid out to measure it, for tests.
  @visibleForTesting
  static int debugMeasures = 0;

  final String title;

  /// A quiet line under the large title; it scrolls away.
  final String? subtitle;

  /// Shows [AppBackButton].
  final bool back;

  /// Icon buttons at the end of the bar.
  final List<Widget> actions;
  final List<Widget>? children;
  final List<Widget>? slivers;

  /// Pull to refresh, also when the content is shorter than the page.
  final RefreshCallback? onRefresh;
  final ScrollController? controller;

  /// Room under [children], e.g. `AppSize.fabClearance`.
  final double bottomPadding;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).top;
    Widget scroll = CustomScrollView(
      controller: controller,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      slivers: [
        _LargeTitle(title: title, back: back, actions: actions, gap: subtitle == null ? AppSpace.lg : AppSpace.xs),
        if (subtitle != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, AppSpace.lg),
            sliver: SliverToBoxAdapter(
              child: Text(subtitle!, style: AppType.rowText.copyWith(color: context.colors.inkSoft)),
            ),
          ),
        ...?slivers,
        if (children != null)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, bottomPadding),
            sliver: SliverList.list(children: children!),
          ),
        // The phone's navigation bar, on a page without a bar of its own.
        if (bottomNavigationBar == null)
          SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
      ],
    );
    if (onRefresh != null) {
      scroll = RefreshIndicator(onRefresh: onRefresh!, edgeOffset: inset + AppSize.titleBar, child: scroll);
    }
    return Scaffold(
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(top: false, bottom: false, child: PageWidth(child: scroll)),
    );
  }
}

/// The pinned title. Its open height is that of the title's one or two lines,
/// so it is measured before the header is laid out.
class _LargeTitle extends StatefulWidget {
  const _LargeTitle({required this.title, required this.back, required this.actions, required this.gap});

  final String title;
  final bool back;
  final List<Widget> actions;
  final double gap;

  @override
  State<_LargeTitle> createState() => _LargeTitleState();
}

class _LargeTitleState extends State<_LargeTitle> {
  /// Holds the bar's actions, to measure them.
  final _actionsKey = GlobalKey();

  /// The actions' width as laid out; until then, a 48 dp button each.
  double? _actionsWidth;

  /// After each frame: the actions' real width (a text button is wider than
  /// an icon), so that a title only travels into the bar if it has room there.
  void _measure(Duration _) {
    if (!mounted) return;
    final box = _actionsKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final width = box.size.width;
    if (_actionsWidth == null || (width - _actionsWidth!).abs() > 0.5) setState(() => _actionsWidth = width);
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.title;
    final back = widget.back;
    final actions = widget.actions;
    final gap = widget.gap;
    if (actions.isNotEmpty) WidgetsBinding.instance.addPostFrameCallback(_measure);
    final actionsWidth = actions.isEmpty ? 0.0 : _actionsWidth ?? actions.length * AppSize.minTouch;
    final p = context.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final bold = MediaQuery.boldTextOf(context);
    final inset = MediaQuery.paddingOf(context).top;
    var style = AppType.screenTitle.copyWith(color: p.ink);
    if (bold) style = style.copyWith(fontWeight: FontWeight.bold);
    final bar = math.max(AppSize.titleBar, scaler.scale(AppType.barTitle.fontSize!) * AppType.barTitle.height!);
    final above = back || actions.isNotEmpty ? bar + AppSpace.sm : AppSpace.xxl;
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);
    return SliverLayoutBuilder(
      // Runs on every scroll frame: the measure and the delegate are kept
      // until what they depend on changes.
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final m = _measureTitle(title, width, scaler, style, direction, locale);
        // One short line has room between the buttons and travels there; any
        // other slides under the bar's lower edge.
        final fits =
            !(back || actions.isNotEmpty) ||
            m.lines == 1 && _TitleDelegate.barStart(back) + m.widest <= width - actionsWidth;
        final delegate = _TitleDelegate(
          title: title,
          style: style,
          back: back,
          actions: actions,
          actionsKey: _actionsKey,
          palette: p,
          inset: inset,
          bar: bar,
          gap: gap,
          fits: fits,
          textHeight: m.height,
          open: math.max(bar, above + m.height + gap),
        );
        final kept = _delegate;
        if (kept == null || !kept.sameAs(delegate)) _delegate = delegate;
        return SliverPersistentHeader(pinned: true, delegate: _delegate!);
      },
    );
  }

  /// The last measure of the title and what it was measured for.
  ({String title, double width, TextScaler scaler, TextStyle style, TextDirection direction, Locale? locale})? _measuredFor;
  ({double height, int lines, double widest})? _measured;

  /// The last delegate handed to the header.
  _TitleDelegate? _delegate;

  /// The title's height, line count and widest line at [width]: laid out
  /// again only when one of its inputs changed.
  ({double height, int lines, double widest}) _measureTitle(
    String title,
    double width,
    TextScaler scaler,
    TextStyle style,
    TextDirection direction,
    Locale? locale,
  ) {
    final key = (title: title, width: width, scaler: scaler, style: style, direction: direction, locale: locale);
    final kept = _measured;
    if (kept != null && _measuredFor == key) return kept;
    LargeTitlePage.debugMeasures++;
    final painter = TextPainter(
      text: TextSpan(text: title, style: style),
      textDirection: direction,
      textScaler: scaler,
      locale: locale,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: math.max(0, width - 2 * AppSpace.lg));
    final lines = painter.computeLineMetrics();
    final m = (
      height: painter.height,
      lines: lines.length,
      widest: lines.fold(0.0, (w, line) => math.max(w, line.width)),
    );
    painter.dispose();
    _measuredFor = key;
    return _measured = m;
  }
}

class _TitleDelegate extends SliverPersistentHeaderDelegate {
  const _TitleDelegate({
    required this.title,
    required this.style,
    required this.back,
    required this.actions,
    required this.actionsKey,
    required this.palette,
    required this.inset,
    required this.bar,
    required this.gap,
    required this.fits,
    required this.textHeight,
    required this.open,
  });

  final String title;
  final TextStyle style;
  final bool back;
  final List<Widget> actions;
  final GlobalKey actionsKey;
  final AppPalette palette;

  /// The status bar, the bar under it, and the open height under it.
  final double inset;
  final double bar;
  final double open;

  /// Between the large title and what follows.
  final double gap;

  /// The title has room between the bar's buttons on its way there.
  final bool fits;

  /// The large title's height when open (one or two lines).
  final double textHeight;

  /// Where the title starts in the bar.
  static double barStart(bool back) => back ? AppSpace.xs + AppSize.minTouch + AppSpace.xs : AppSpace.lg;

  @override
  double get minExtent => inset + bar;

  @override
  double get maxExtent => inset + open;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final range = maxExtent - minExtent;
    final t = range == 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    final small = AppType.barTitle.fontSize! / AppType.screenTitle.fontSize!;
    final barTitleStart = barStart(back);
    final barLine = style.fontSize! * small * AppType.barTitle.height!;
    final landing = (bar - MediaQuery.textScalerOf(context).scale(barLine)) / 2;
    final bottom = lerpDouble(gap, landing, t)!;
    final scale = lerpDouble(1, small, t)!;
    // How strongly the bar's title shows. One that fits travels into the bar,
    // which takes over at the very end. Any other slides under the bar's lower
    // edge: the bar's title comes in as much as the large one is hidden, so
    // that one of the two can always be read.
    final double swap;
    if (fits) {
      swap = (4 * t - 3).clamp(0.0, 1.0);
    } else {
      final extent = math.max(minExtent, maxExtent - shrinkOffset);
      final lower = extent - bottom;
      final drawn = textHeight * scale;
      final seen = (lower - math.max(inset + bar, lower - drawn)).clamp(0.0, drawn);
      swap = drawn == 0 ? 1.0 : 1 - seen / drawn;
    }
    // Screen readers meet one of the two: the one that shows more.
    final barSpeaks = swap >= 0.5;
    // Sideways first, to be past the back button when it gets there. One that
    // stays under the bar keeps the screen's margins.
    final aside = fits ? math.min(1.0, 1.5 * t) : 0.0;
    final header = Semantics(
      // As `AppBar` does: the title names the page when it opens.
      namesRoute: switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.macOS => null,
        _ => true,
      },
      header: true,
      child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
    );
    return Material(
      color: palette.page,
      shape: Border(bottom: shrinkOffset > range ? BorderSide(color: palette.line) : BorderSide.none),
      child: ClipRect(
        child: Stack(
          children: [
            if (swap < 1)
              Positioned.fill(
                top: fits ? 0 : inset + bar,
                child: ClipRect(
                  child: Stack(
                    children: [
                      PositionedDirectional(
                        start: lerpDouble(AppSpace.lg, barTitleStart, aside),
                        // As wide as when open, so that its lines stay the same.
                        end: lerpDouble(AppSpace.lg, 2 * AppSpace.lg - barTitleStart, aside),
                        bottom: bottom,
                        child: ExcludeSemantics(
                          excluding: barSpeaks,
                          child: Opacity(
                            // Under the bar it is hidden by the bar's edge.
                            opacity: fits ? 1 - swap : 1,
                            child: Align(
                              alignment: AlignmentDirectional.bottomStart,
                              heightFactor: 1,
                              child: Transform.scale(
                                scale: scale,
                                alignment: AlignmentDirectional.bottomStart.resolve(Directionality.of(context)),
                                child: header,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              top: inset,
              left: 0,
              right: 0,
              height: bar,
              child: IconButtonTheme(
                data: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: palette.accent)),
                child: Row(
                  children: [
                    if (back)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(start: AppSpace.xs),
                        child: AppBackButton(),
                      ),
                    Expanded(
                      child: swap == 0
                          ? const SizedBox.shrink()
                          : Padding(
                              padding: EdgeInsetsDirectional.only(
                                start: back ? AppSpace.xs : AppSpace.lg,
                                end: AppSpace.sm,
                              ),
                              child: Opacity(
                                opacity: swap,
                                child: ExcludeSemantics(
                                  excluding: !barSpeaks,
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppType.barTitle.copyWith(color: palette.ink),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                    if (actions.isNotEmpty)
                      Row(key: actionsKey, mainAxisSize: MainAxisSize.min, children: actions),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Whether [other] would draw the same header: then it is not swapped in.
  /// The actions count by identity, as the page builds new ones each time.
  bool sameAs(_TitleDelegate other) =>
      title == other.title &&
      style == other.style &&
      back == other.back &&
      identical(actions, other.actions) &&
      actionsKey == other.actionsKey &&
      palette == other.palette &&
      inset == other.inset &&
      bar == other.bar &&
      gap == other.gap &&
      fits == other.fits &&
      textHeight == other.textHeight &&
      open == other.open;

  // A new delegate is only made when something changed (see `sameAs`).
  @override
  bool shouldRebuild(_TitleDelegate old) => true;
}
