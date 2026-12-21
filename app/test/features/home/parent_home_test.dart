import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/children/presentation/children_page.dart';
import 'package:school_followup/core/theme.dart';
import 'package:school_followup/features/home/presentation/parent_home.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';
import '../children/children_fixtures.dart';
import '../notifications/notifications_fixtures.dart';
import 'home_fixtures.dart';

FakeBackend _parent({Map<String, Object?> card = const {}}) {
  final backend = parentBackend([childJson('s1', 'محمد', 'الأمين', className: 'حلقة عمر بن الخطاب')]);
  backend.childCards['s1'] = {
    'hizbMemorized': 37.0,
    'hizbTotal': 60,
    'percent': 0.62,
    'lastSessionDate': '2026-12-21',
    'lastNew': {'date': '2026-12-21', 'label': 'يس ١–٢٧'},
    'attendanceRate30d': 0.95,
    ...card,
  };
  return backend;
}

void main() {
  testWidgets('cardShowsHizbOfTotal', (tester) async {
    await startHome(tester, _parent(), iid: null);
    expect(find.byType(ParentHomeView), findsOneWidget);
    final card = find.byKey(const Key('childCard-s1'));
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('محمد الأمين')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('مسجد النور · حلقة عمر بن الخطاب · ورش')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('37 من 60 حزبًا')), findsOneWidget);
    final texts = tester.widgetList<Text>(find.descendant(of: card, matching: find.byType(Text)));
    for (final t in texts) {
      expect(t.data ?? t.textSpan?.toPlainText() ?? '', isNot(contains('/')));
    }
  });

  testWidgets('cardShowsLastSessionLastNewAttendance', (tester) async {
    final h = await startHome(tester, _parent(), iid: null);
    final card = find.byKey(const Key('childCard-s1'));
    expect(find.descendant(of: card, matching: find.text('أمس')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('95٪')), findsOneWidget);
    final lastNew = tester.widget<Text>(find.descendant(of: card, matching: find.text('يس ١–٢٧')));
    expect(lastNew.style?.fontFamily, quranFontFamily);
    expect(lastNew.style?.fontFamily, 'AmiriQuran');

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(h.topLocation, '/children/s1');
  });

  testWidgets('the last memorization has its own full line, never cut, at 360', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const range = 'الحزب 60، الثمن 7';
    await startHome(
      tester,
      _parent(card: {'lastNew': {'date': '2026-12-21', 'label': range}}),
      iid: null,
    );
    final line = find.byKey(const Key('lastNew-s1'));
    expect(line, findsOneWidget);
    expect(find.descendant(of: line, matching: find.text('آخر حفظ')), findsOneWidget);
    final text = find.descendant(of: line, matching: find.text(range));
    expect(tester.widget<Text>(text).style?.fontFamily, 'AmiriQuran');
    expect(tester.renderObject<RenderParagraph>(text).didExceedMaxLines, isFalse);
    // The line spans the card: wider than a third of it (a mini box).
    final card = tester.getSize(find.byKey(const Key('childCard-s1'))).width;
    expect(tester.getSize(line).width, greaterThan(card * 0.8));
  });

  testWidgets('a card without data shows dashes', (tester) async {
    await startHome(
      tester,
      _parent(card: {'lastSessionDate': null, 'lastNew': null, 'attendanceRate30d': null}),
      iid: null,
    );
    final card = find.byKey(const Key('childCard-s1'));
    expect(find.descendant(of: card, matching: find.text('—')), findsNWidgets(3));
  });

  testWidgets('latestThreeNotificationsAndSeeAll', (tester) async {
    final backend = _parent()
      ..notifications = [
        for (var i = 0; i < 5; i++)
          notificationJson(
            'n$i',
            title: 'إشعار $i',
            createdAt: DateTime.utc(2026, 12, 22, 9).subtract(Duration(hours: i)),
          ),
      ];
    final h = await startHome(tester, backend, iid: null);
    await tester.scrollUntilVisible(find.text('آخر الإشعارات'), 200);
    for (var i = 0; i < 3; i++) {
      await tester.scrollUntilVisible(find.text('إشعار $i'), 100);
      expect(find.text('إشعار $i'), findsOneWidget);
    }
    expect(find.text('إشعار 3'), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('notificationsSeeAll')), -100);
    await tester.tap(find.byKey(const Key('notificationsSeeAll')));
    await tester.pumpAndSettle();
    expect(h.topLocation, '/notifications');
  });

  testWidgets('noChildrenEmptyState', (tester) async {
    await startHome(tester, parentBackend([]), iid: null);
    expect(find.byKey(const Key('noChildren')), findsOneWidget);
    expect(find.text('لا يوجد أبناء مرتبطون بحسابك'), findsOneWidget);
  });

  testWidgets('userSwitchNeverShowsPreviousHome', (tester) async {
    final backend = parentBackend([childJson('s1', 'يوسف', 'بن علي')], userId: 'uA', displayName: 'أ');
    final h = await startApp(tester, '/children', backend: backend, refreshToken: 'r1');
    // «أبنائي» shows the home's child cards under its own large title.
    expect(find.byType(ChildrenPage), findsOneWidget);
    expect(find.text('يوسف بن علي'), findsOneWidget);

    await tester.tap(find.byKey(const Key('menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(h.location, startsWith('/login'));

    backend
      ..me = {...backend.me, 'id': 'uB', 'displayName': 'ب', 'childrenCount': 1}
      ..children = [childJson('s7', 'سلمى', 'بوزيد')]
      ..childProgress['s7'] = childProgressJson();
    await tester.enterText(find.byKey(const Key('email')), 'b@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password1');
    await tester.tap(find.byKey(const Key('submit')));
    for (var i = 0; i < 40 && find.text('سلمى بوزيد').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      expect(find.text('يوسف بن علي'), findsNothing, reason: 'frame $i shows the previous user\'s child');
    }
    await tester.pumpAndSettle();
    expect(find.byType(ParentHomeView), findsOneWidget);
    expect(find.byKey(const Key('childCard-s7')), findsOneWidget);
    expect(find.text('سلمى بوزيد'), findsOneWidget);
    expect(find.text('يوسف بن علي'), findsNothing);
    expect(find.byKey(const Key('childCard-s1')), findsNothing);
  });

  testWidgets('parentHomeFitsAt360WithLongNames', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const long = 'عبدالرحمنبنعبداللهالمصطفىالأمي';
    final backend =
        parentBackend([
            for (var i = 0; i < 3; i++) childJson('s$i', long, long, institutionName: long, className: long),
          ])
          ..notifications = [
            for (var i = 0; i < 3; i++)
              notificationJson('n$i', title: long * 2, body: long * 3, createdAt: DateTime.utc(2026, 12, 20, 9)),
          ];
    for (var i = 0; i < 3; i++) {
      backend.childCards['s$i'] = {
        'hizbMemorized': 59.5,
        'percent': 0.99,
        'lastSessionDate': '2026-11-01',
        'lastNew': {'date': '2026-11-01', 'label': 'سورة $long ١٢٨–٢٨٦'},
        'attendanceRate30d': 1.0,
      };
    }
    await startHome(tester, backend, iid: null);
    expect(find.byType(ParentHomeView), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 12; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
