import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/page_width.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/features/children/presentation/children_page.dart';
import 'package:school_followup/core/ui/home_header.dart';
import 'package:school_followup/features/home/presentation/parent_home.dart';
import 'package:school_followup/features/home/presentation/teacher_home.dart';
import 'package:school_followup/features/institutions/presentation/institutions_page.dart';
import 'package:school_followup/features/institutions/presentation/members_page.dart';
import 'package:school_followup/features/more/presentation/more_page.dart';
import 'package:school_followup/features/notifications/presentation/notifications_page.dart';
import 'package:school_followup/features/roster/presentation/classes_page.dart';

import '../../features/auth/auth_harness.dart';
import '../../features/children/children_fixtures.dart';
import '../../features/home/home_fixtures.dart';

const _chosen = <String, Object>{'current_institution_id': 'i1', 'current_institution_user': 'u1'};

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }
}

void wide(WidgetTester tester) {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The [PageWidth] column inside [page]: at most the token wide, centered.
void expectCentered(WidgetTester tester, Finder page) {
  final column = find.descendant(of: page, matching: find.byType(PageWidth));
  expect(column, findsOneWidget);
  final content = find.descendant(of: column, matching: find.byType(Scrollable)).first;
  final rect = tester.getRect(content);
  expect(rect.width, lessThanOrEqualTo(AppSize.pageMaxWidth));
  expect(rect.center.dx, moreOrLessEquals(700, epsilon: 1));
}

/// A home: its header's ground spans the screen, its [content] (and the
/// header's own) is at most the token wide, centered.
void expectHomeCentered(WidgetTester tester, Finder content) {
  expect(tester.getSize(find.byKey(HomeHeader.groundKey)).width, 1400);
  final pill = tester.getRect(find.byKey(HomeHeader.pillKey));
  expect(pill.center.dx, moreOrLessEquals(700, epsilon: 1));
  final rect = tester.getRect(content);
  expect(rect.width, lessThanOrEqualTo(AppSize.pageMaxWidth));
  expect(rect.center.dx, moreOrLessEquals(700, epsilon: 1));
}

void main() {
  testWidgets('PageWidth caps and centers its child, and is a no-op on a phone', (tester) async {
    wide(tester);
    await tester.pumpWidget(const MaterialApp(home: PageWidth(child: SizedBox.expand(key: Key('c')))));
    var rect = tester.getRect(find.byKey(const Key('c')));
    expect(rect.width, AppSize.pageMaxWidth);
    expect(rect.center.dx, 700);
    expect(rect.height, 900);

    tester.view.physicalSize = const Size(360, 640);
    await tester.pumpAndSettle();
    rect = tester.getRect(find.byKey(const Key('c')));
    expect(rect.width, 360);
  });

  testWidgets('the staff and parent homes are capped at 1400 px', (tester) async {
    wide(tester);
    await startApp(tester, '/', backend: staffBackend(), refreshToken: 'r1', prefs: _chosen);
    await _settle(tester);
    expect(find.byType(TeacherHomeView), findsOneWidget);
    expectHomeCentered(tester, find.byKey(const Key('homeClass-c1')));

    await tester.pumpWidget(const SizedBox());
    await startApp(tester, '/', backend: parentBackend([childJson('s1', 'يوسف', 'بن علي')]), refreshToken: 'r1');
    await _settle(tester);
    expect(find.byType(ParentHomeView), findsOneWidget);
    expectHomeCentered(tester, find.byKey(const Key('childCard-s1')));
  });

  testWidgets('the main lists are capped at 1400 px', (tester) async {
    wide(tester);
    for (final (location, type) in [
      ('/i/i1/classes', ClassesPage),
      ('/notifications', NotificationsPage),
      ('/more', MorePage),
      ('/i/i1/members', MembersPage),
      ('/institutions', InstitutionsPage),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await startApp(tester, location, refreshToken: 'r1', prefs: _chosen);
      await _settle(tester);
      expectCentered(tester, find.byType(type));
    }

    await tester.pumpWidget(const SizedBox());
    await startApp(tester, '/children', backend: parentBackend([childJson('s1', 'يوسف', 'بن علي')]), refreshToken: 'r1');
    expectCentered(tester, find.byType(ChildrenPage));
  });
}
