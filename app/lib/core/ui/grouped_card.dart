import 'package:flutter/material.dart';

import 'tokens.dart';

/// Rows sharing one card, with hairlines between them. An `AppListRow` inside
/// it draws no card of its own; one row alone looks like a plain card.
class GroupedCard extends StatelessWidget {
  const GroupedCard({super.key, required this.children, this.discs = true});

  /// On each hairline, for tests.
  static const hairlineKey = Key('groupedCardHairline');

  final List<Widget> children;

  /// The rows start with a disc: the hairlines begin after it, where the text
  /// does. False for rows of text only.
  final bool discs;

  /// Whether [context] is inside a grouped card, which already has the ground.
  static bool holds(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InGroup>() != null;

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final indent = discs ? AppSpace.lg + AppSize.avatar + AppSpace.lg : AppSpace.lg;
    return Material(
      color: p.card,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.cardAll, side: p.cardSide),
      clipBehavior: Clip.antiAlias,
      child: _InGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in children.indexed) ...[
              if (i > 0)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: indent),
                  child: ColoredBox(key: hairlineKey, color: p.line, child: const SizedBox(height: 1)),
                ),
              row,
            ],
          ],
        ),
      ),
    );
  }
}

class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  @override
  bool updateShouldNotify(_InGroup oldWidget) => false;
}
