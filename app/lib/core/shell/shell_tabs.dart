import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// The bottom bar's destinations, in their fixed order.
enum ShellTab { home, classes, members, notifications, more }

/// The union of the tabs of [roles], in the fixed order (at most 5): the
/// classes tab for teachers and admins, the members tab for admins, both only
/// once an institution is chosen.
List<ShellTab> tabsFor({required Set<Role> roles, required bool hasInstitution}) => [
  ShellTab.home,
  if (hasInstitution && (roles.contains(Role.TEACHER) || roles.contains(Role.ADMIN))) ShellTab.classes,
  if (hasInstitution && roles.contains(Role.ADMIN)) ShellTab.members,
  ShellTab.notifications,
  ShellTab.more,
];

/// Where tab [t] lives; [iid] is the chosen institution.
String tabLocation(ShellTab t, String? iid) => switch (t) {
  ShellTab.home => '/',
  ShellTab.classes => '/i/$iid/classes',
  ShellTab.members => '/i/$iid/members',
  ShellTab.notifications => '/notifications',
  ShellTab.more => '/more',
};

String tabLabel(ShellTab t, AppLocalizations l) => switch (t) {
  ShellTab.home => l.tabHome,
  ShellTab.classes => l.tabClasses,
  ShellTab.members => l.tabMembers,
  ShellTab.notifications => l.tabNotifications,
  ShellTab.more => l.tabMore,
};

IconData tabIcon(ShellTab t) => switch (t) {
  ShellTab.home => Icons.home_outlined,
  ShellTab.classes => Icons.menu_book_outlined,
  ShellTab.members => Icons.group_outlined,
  ShellTab.notifications => Icons.notifications_outlined,
  ShellTab.more => Icons.more_horiz,
};
