import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// [child] (an icon) with the number of unread ones on its corner; nothing on
/// it at 0. The button around it says the number to screen readers.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count, required this.child, this.backgroundColor, this.textColor});

  final int count;
  final Widget child;

  /// The badge's fill and digits; the theme's (bad) when not given. The home
  /// header gives its own, which read on its gradient.
  final Color? backgroundColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) => count <= 0
      ? child
      : Badge(
          backgroundColor: backgroundColor,
          textColor: textColor,
          label: ExcludeSemantics(
            child: Text(count > 99 ? AppLocalizations.of(context).notificationsBadgeCapped : '$count'),
          ),
          child: child,
        );
}
