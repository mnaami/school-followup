import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/features/home/presentation/home_page.dart';
import 'package:school_followup/features/institutions/presentation/create_institution_page.dart';
import 'package:school_followup/features/institutions/presentation/institutions_page.dart';
import 'package:school_followup/features/institutions/presentation/members_page.dart';
import 'package:school_followup/features/institutions/presentation/settings_page.dart';

import '../auth/auth_harness.dart';

/// Opens the institutions list from outside the shell (as «المزيد» does), then
/// runs [action] on it.
Future<Harness> _fromMore(WidgetTester tester) async {
  final h = await startApp(
    tester,
    '/more',
    refreshToken: 'r1',
    prefs: {'current_institution_id': 'i2', 'current_institution_user': 'u1'},
  );
  await waitForLoad(tester);
  await tapAndWait(tester, find.byKey(const Key('moreInstitutions')));
  expect(find.byType(InstitutionsPage), findsOneWidget);
  return h;
}

void main() {
  testWidgets('every institutions-list tile action opens cleanly from outside the shell', (tester) async {
    // The tile itself: selects and goes home.
    var h = await _fromMore(tester);
    await tapAndWait(tester, find.byKey(const Key('institution-i1')));
    expect(tester.takeException(), isNull);
    expect(h.location, '/');
    expect(find.byType(HomePage), findsOneWidget);
    expect(h.container.read(currentInstitutionProvider), 'i1');

    // Members: a tab, so it is selected and reached with go.
    await tester.pumpWidget(const SizedBox());
    h = await _fromMore(tester);
    await tapAndWait(tester, find.byKey(const Key('members-i1')));
    expect(tester.takeException(), isNull);
    expect(h.location, '/i/i1/members');
    expect(find.byType(MembersPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    // Settings: a detail screen, pushed over the list.
    await tester.pumpWidget(const SizedBox());
    h = await _fromMore(tester);
    await tapAndWait(tester, find.byKey(const Key('settings-i1')));
    expect(tester.takeException(), isNull);
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(InstitutionsPage), findsOneWidget);

    // Create: a detail screen too.
    await tester.pumpWidget(const SizedBox());
    h = await _fromMore(tester);
    await tapAndWait(tester, find.byKey(const Key('create')));
    expect(tester.takeException(), isNull);
    expect(find.byType(CreateInstitutionPage), findsOneWidget);
  });
}
