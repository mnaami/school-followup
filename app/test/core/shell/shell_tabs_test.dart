import 'package:api_client/api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/shell/shell_tabs.dart';
import 'package:school_followup/l10n/app_localizations.dart';

void main() {
  test('tabsFor gives the union of tabs in a fixed order', () {
    expect(tabsFor(roles: {Role.TEACHER}, hasInstitution: true), [
      ShellTab.home,
      ShellTab.classes,
      ShellTab.notifications,
      ShellTab.more,
    ]);
    expect(tabsFor(roles: {}, hasInstitution: false), [ShellTab.home, ShellTab.notifications, ShellTab.more]);
    expect(tabsFor(roles: {Role.ADMIN}, hasInstitution: true), [
      ShellTab.home,
      ShellTab.classes,
      ShellTab.members,
      ShellTab.notifications,
      ShellTab.more,
    ]);
    expect(tabsFor(roles: {Role.ADMIN, Role.TEACHER}, hasInstitution: true), [
      ShellTab.home,
      ShellTab.classes,
      ShellTab.members,
      ShellTab.notifications,
      ShellTab.more,
    ]);
  });

  test('roles without a chosen institution add no tabs', () {
    expect(tabsFor(roles: {Role.ADMIN, Role.TEACHER}, hasInstitution: false), [
      ShellTab.home,
      ShellTab.notifications,
      ShellTab.more,
    ]);
  });

  test('neverMoreThanFive', () {
    for (final roles in [
      <Role>{},
      {Role.TEACHER},
      {Role.ADMIN},
      {Role.ADMIN, Role.TEACHER},
    ]) {
      for (final has in [true, false]) {
        expect(tabsFor(roles: roles, hasInstitution: has).length, lessThanOrEqualTo(5));
      }
    }
  });

  test('tabLocation', () {
    expect(tabLocation(ShellTab.home, 'i1'), '/');
    expect(tabLocation(ShellTab.classes, 'i1'), '/i/i1/classes');
    expect(tabLocation(ShellTab.members, 'i1'), '/i/i1/members');
    expect(tabLocation(ShellTab.notifications, null), '/notifications');
    expect(tabLocation(ShellTab.more, null), '/more');
  });

  testWidgets('labelsAreSpecLabels', (tester) async {
    late AppLocalizations l;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            l = AppLocalizations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(
      [for (final t in ShellTab.values) tabLabel(t, l)],
      ['الرئيسية', 'الحلقات', 'الأعضاء', 'الإشعارات', 'المزيد'],
    );
    expect(
      [for (final t in ShellTab.values) tabIcon(t)],
      [Icons.home_outlined, Icons.menu_book_outlined, Icons.group_outlined, Icons.notifications_outlined, Icons.more_horiz],
    );
  });
}
