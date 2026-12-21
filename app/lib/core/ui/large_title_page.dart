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
        if (bottomNavigationBar == null) SliverPadding(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom)),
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
class _LargeTitle extends StatelessWidget {
  const _LargeTitle({required this.title, required this.back, required this.actions, required this.gap});

  final String title;
  final bool back;
  final List<Widget> actions;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final bold = MediaQuery.boldTextOf(context);
    final inset = MediaQuery.paddingOf(context).top;
    var style = AppType.screenTitle.copyWith(color: p.ink);
    if (bold) style = style.copyWith(fontWeight: FontWeight.bold);
    final bar = math.max(AppSize.titleBar, scaler.scale(AppType.barTitle.fontSize!) * AppType.barTitle.height!);
    final above = back || actions.isNotEmpty ? bar + AppSpace.sm : AppSpace.xxl;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: title, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 2,
          ellipsis: '…',
        )..layout(maxWidth: math.max(0, constraints.crossAxisExtent - 2 * AppSpace.lg));
        final height = painter.height;
        final lines = painter.computeLineMetrics();
        final widest = lines.fold(0.0, (w, line) => math.max(w, line.width));
        // One short line has room between the buttons and travels there; any
        // other slides under the bar's lower edge.
        final fits =
            !(back || actions.isNotEmpty) ||
            lines.length == 1 &&
                _TitleDelegate.barStart(back) + widest <=
                    constraints.crossAxisExtent - actions.length * AppSize.minTouch;
        painter.dispose();
        return SliverPersistentHeader(
          pinned: true,
          delegate: _TitleDelegate(
            title: title,
            style: style,
            back: back,
            actions: actions,
            palette: p,
            inset: inset,
            bar: bar,
            gap: gap,
            fits: fits,
            open: math.max(bar, above + height + gap),
          ),
        );
      },
    );
  }
}

class _TitleDelegate extends SliverPersistentHeaderDelegate {
  const _TitleDelegate({
    required this.title,
    required this.style,
    required this.back,
    required this.actions,
    required this.palette,
    required this.inset,
    required this.bar,
    required this.gap,
    required this.fits,
    required this.open,
  });

  final String title;
  final TextStyle style;
  final bool back;
  final List<Widget> actions;
  final AppPalette palette;

  /// The status bar, the bar under it, and the open height under it.
  final double inset;
  final double bar;
  final double open;

  /// Between the large title and what follows.
  final double gap;

  /// The title has room between the bar's buttons on its way there.
  final bool fits;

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
    // The large title travels to the place and size of the bar's, which takes
    // over at the very end. Screen readers meet one of the two.
    final swap = (4 * t - 3).clamp(0.0, 1.0);
    final small = AppType.barTitle.fontSize! / AppType.screenTitle.fontSize!;
    final barTitleStart = barStart(back);
    // Sideways first, to be past the back button when it gets there.
    final aside = math.min(1.0, 1.5 * t);
    final barLine = style.fontSize! * small * AppType.barTitle.height!;
    final landing = (bar - MediaQuery.textScalerOf(context).scale(barLine)) / 2;
    final header = Semantics(
      // As `AppBar` does: the title names the page when it opens.
      namesRoute: switch (defaultTargetPlatform) {
        TargetPlatform.iOS || TargetPlatform.macOS => null,
        _ => true,
      },
      header: true,
      child: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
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
                        bottom: lerpDouble(gap, landing, t),
                        child: ExcludeSemantics(
                          excluding: swap > 0,
                          child: Opacity(
                            opacity: 1 - swap,
                            child: Align(
                              alignment: AlignmentDirectional.bottomStart,
                              heightFactor: 1,
                              child: Transform.scale(
                                scale: lerpDouble(1, small, t),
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
                    if (back) const Padding(padding: EdgeInsetsDirectional.only(start: AppSpace.xs), child: AppBackButton()),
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
                    ...actions,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The actions may be new widgets with every build of the page.
  @override
  bool shouldRebuild(_TitleDelegate old) => true;
}
