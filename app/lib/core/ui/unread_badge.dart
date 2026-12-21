import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// [child] (an icon) with the number of unread ones on its corner; nothing on
/// it at 0. The button around it says the number to screen readers.
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => count <= 0
      ? child
      : Badge(
          label: ExcludeSemantics(
            child: Text(count > 99 ? AppLocalizations.of(context).notificationsBadgeCapped : '$count'),
          ),
          child: child,
        );
}
