import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/outbox/outbox_item.dart';
import 'package:school_followup/core/ui/home_header.dart';
import 'package:school_followup/core/ui/quick_action.dart';
import 'package:school_followup/core/ui/states.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/features/home/presentation/admin_home.dart';
import 'package:school_followup/features/home/presentation/home_actions.dart';
import 'package:school_followup/features/home/presentation/home_layout.dart';
import 'package:school_followup/features/home/presentation/parent_home.dart';
import 'package:school_followup/features/home/presentation/teacher_home.dart';

import '../../core/fake_backend.dart';
import '../../l10n/main_screens.dart' show loadUiFont;
import '../auth/auth_harness.dart';
import '../children/children_fixtures.dart';
import '../notifications/notifications_fixtures.dart' show notificationJson;
import 'home_fixtures.dart';

FakeBackend _teacher(List<Map<String, Object?>> classes, {List<String> roles = const ['TEACHER'], int unread = 0}) =>
    staffBackend(
      roles: roles,
      home: homeJson(
        unread: unread,
        teacher: teacherSectionJson(classes: classes, followUp: const [], recordedTodayCount: 0),
        admin: roles.contains('ADMIN') ? adminSectionJson() : null,
      ),
    );

FakeBackend _admin() => staffBackend(roles: ['ADMIN'], home: homeJson(admin: adminSectionJson()));

final _one = [homeClassJson('c1', 'حلقة البراعم')];
final _two = [homeClassJson('c1', 'حلقة البراعم'), homeClassJson('c2', 'حلقة النور')];

Finder _inHeader(Finder f) => find.descendant(of: find.byType(HomeHeader), matching: f);

Future<String> _tapTo(WidgetTester tester, HomeHarness h, Finder target) async {
  await tester.tap(target);
  await settleHome(tester);
  return h.topLocation;
}

void main() {
  group('teacher actions', () {
    testWidgets('no class: neither recording nor a new student, follow-up and more stay', (tester) async {
      final h = await startHome(tester, _teacher(const []));
      expect(find.byKey(HomeActionKeys.record), findsNothing);
      expect(find.byKey(HomeActionKeys.newStudent), findsNothing);
      expect(find.byType(QuickAction), findsNWidgets(2));
      expect(await _tapTo(tester, h, find.byKey(HomeActionKeys.followUp)), '/i/i1/follow-up');
    });

    testWidgets('one class: a new student goes straight to its form', (tester) async {
      final h = await startHome(tester, _teacher(_one));
      expect(find.byType(QuickAction), findsNWidgets(4));
      expect(await _tapTo(tester, h, find.byKey(HomeActionKeys.newStudent)), '/i/i1/classes/c1/students/new');
    });

    testWidgets('several classes: a new student asks which class', (tester) async {
      final h = await startHome(tester, _teacher(_two));
      await tester.tap(find.byKey(HomeActionKeys.newStudent));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('studentPick-c1')), findsOneWidget);
      expect(find.byKey(const Key('studentPick-c2')), findsOneWidget);
      expect(await _tapTo(tester, h, find.byKey(const Key('studentPick-c2'))), '/i/i1/classes/c2/students/new');
    });

    testWidgets('the actions are in the order of the pictures, evenly spread', (tester) async {
      await startHome(tester, _teacher(_one));
      final keys = [HomeActionKeys.record, HomeActionKeys.newStudent, HomeActionKeys.followUp, HomeActionKeys.more];
      final xs = [for (final k in keys) tester.getCenter(find.byKey(k)).dx];
      for (var i = 1; i < xs.length; i++) {
        expect(xs[i], lessThan(xs[i - 1]), reason: 'right to left');
      }
      final gaps = {for (var i = 1; i < xs.length; i++) (xs[i - 1] - xs[i]).round()};
      expect(gaps, hasLength(1));
      for (final k in keys) {
        expect(tester.getSize(find.byKey(k)).width, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('fewer than four are spread over the width', (tester) async {
      await startHome(tester, _teacher(const []));
      final a = tester.getCenter(find.byKey(HomeActionKeys.followUp)).dx;
      final b = tester.getCenter(find.byKey(HomeActionKeys.more)).dx;
      // Two halves of the header's content, as wide as its dashed rule.
      final rule = tester.getRect(find.byKey(HomeHeader.ruleKey));
      expect(a, moreOrLessEquals(rule.left + rule.width * 3 / 4, epsilon: 1));
      expect(b, moreOrLessEquals(rule.left + rule.width / 4, epsilon: 1));
    });

    testWidgets('more opens the more tab', (tester) async {
      final h = await startHome(tester, _teacher(_one));
      expect(await _tapTo(tester, h, find.byKey(HomeActionKeys.more)), '/more');
    });

    testWidgets('a teacher who is also admin keeps the teacher actions', (tester) async {
      await startHome(tester, _teacher(_one, roles: ['ADMIN', 'TEACHER']));
      expect(find.byType(TeacherHomeView), findsOneWidget);
      for (final k in [HomeActionKeys.record, HomeActionKeys.newStudent, HomeActionKeys.followUp, HomeActionKeys.more]) {
        expect(find.byKey(k), findsOneWidget);
      }
      expect(find.byKey(HomeActionKeys.newClass), findsNothing);
    });
  });

  group('admin actions', () {
    testWidgets('new class opens the dialog of the classes page', (tester) async {
      await startHome(tester, _admin());
      await tester.tap(find.byKey(HomeActionKeys.newClass));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('className')), findsOneWidget);
      expect(find.byKey(const Key('classSave')), findsOneWidget);
    });

    testWidgets('members, settings and more', (tester) async {
      var h = await startHome(tester, _admin());
      expect(await _tapTo(tester, h, find.byKey(HomeActionKeys.members)), '/i/i1/members');
      await tester.pumpWidget(const SizedBox());
      h = await startHome(tester, _admin());
      expect(await _tapTo(tester, h, find.byKey(HomeActionKeys.settings)), '/i/i1/settings');
      await tester.pumpWidget(const SizedBox());
      h = await startHome(tester, _admin());
      expect(await _tapTo(tester, h, find.byKey(HomeActionKeys.more)), '/more');
    });

    testWidgets('an admin who teaches nothing can neither record nor add a student from the home', (tester) async {
      await startHome(tester, _admin());
      expect(find.byType(AdminHomeView), findsOneWidget);
      expect(find.byKey(HomeActionKeys.record), findsNothing);
      expect(find.byKey(HomeActionKeys.newStudent), findsNothing);
      expect(find.byType(QuickAction), findsNWidgets(4));
    });

    testWidgets('the header figure is the students, the rest are in the row under it', (tester) async {
      await startHome(tester, _admin());
      expect(_inHeader(find.text('128')), findsOneWidget);
      expect(_inHeader(find.text('الطلاب')), findsOneWidget);
      final row = find.byKey(const Key('homeFigures'));
      for (final t in ['9', 'الحلقات', '31', 'حصص هذا الأسبوع', '88٪', 'الحضور (7 أيام)']) {
        expect(find.descendant(of: row, matching: find.text(t)), findsOneWidget, reason: t);
      }
    });
  });

  group('parent', () {
    testWidgets('a small header: the role, the bell, no figure, no action', (tester) async {
      final backend = parentBackend([childJson('s1', 'محمد', 'الأمين')], displayName: 'علي')
        ..notifications = [notificationJson('n1', createdAt: DateTime.utc(2026, 12, 22, 8))];
      final h = await startHome(tester, backend, iid: null);
      expect(find.byType(ParentHomeView), findsOneWidget);
      expect(_inHeader(find.text('علي')), findsOneWidget);
      expect(_inHeader(find.text('ولي الأمر')), findsOneWidget);
      expect(find.byType(QuickAction), findsNothing);
      expect(find.byKey(HomeHeader.ruleKey), findsNothing);
      expect(find.byKey(StaffHomeHeader.settingsKey), findsNothing);
      expect(find.byIcon(Icons.chevron_right), findsNothing, reason: 'the pill opens nothing');
      expect(await _tapTo(tester, h, find.byKey(StaffHomeHeader.bellKey)), '/notifications');
    });
  });

  group('header', () {
    testWidgets('the pill opens the institutions, the bell the notifications', (tester) async {
      var h = await startHome(tester, _teacher(_one));
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(await _tapTo(tester, h, find.byKey(HomeHeader.pillKey)), '/institutions');
      await tester.pumpWidget(const SizedBox());
      h = await startHome(tester, _teacher(_one));
      expect(await _tapTo(tester, h, find.byKey(StaffHomeHeader.bellKey)), '/notifications');
    });

    testWidgets('settings beside the pill only for admins', (tester) async {
      await startHome(tester, _teacher(_one));
      expect(find.byKey(StaffHomeHeader.settingsKey), findsNothing);

      await tester.pumpWidget(const SizedBox());
      var h = await startHome(tester, _teacher(_one, roles: ['ADMIN', 'TEACHER']));
      final settings = tester.getCenter(find.byKey(StaffHomeHeader.settingsKey)).dx;
      final bell = tester.getCenter(find.byKey(StaffHomeHeader.bellKey)).dx;
      expect(settings, greaterThan(bell), reason: 'settings on the start side (right in Arabic)');
      expect(await _tapTo(tester, h, find.byKey(StaffHomeHeader.settingsKey)), '/i/i1/settings');

      await tester.pumpWidget(const SizedBox());
      h = await startHome(tester, _admin());
      expect(find.byKey(StaffHomeHeader.settingsKey), findsOneWidget);
    });

    testWidgets('the bell shows the unread count on its end side and says it', (tester) async {
      final handle = tester.ensureSemantics();
      await startHome(tester, _teacher(_one, unread: 3));
      final bell = find.byKey(StaffHomeHeader.bellKey);
      final badge = find.descendant(of: bell, matching: find.byType(Badge));
      expect(find.descendant(of: badge, matching: find.text('3')), findsOneWidget);
      expect(tester.getCenter(bell).dx, lessThan(180), reason: 'end side: left in Arabic');
      expect(find.descendant(of: bell, matching: find.byTooltip('الإشعارات، 3 غير مقروءة')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await startHome(tester, _teacher(_one));
      expect(find.descendant(of: find.byKey(StaffHomeHeader.bellKey), matching: find.byType(Badge)), findsNothing);
      handle.dispose();
    });

    testWidgets('unsent saves show on the header and open their sheet', (tester) async {
      await startHome(tester, _teacher(_one), overrides: [await outboxWith(tester, OutboxStatus.pending)]);
      final badge = _inHeader(find.byKey(const Key('outboxBadge')));
      expect(badge, findsOneWidget);
      final icon = tester.widget<Icon>(find.descendant(of: badge, matching: find.byIcon(Icons.cloud_upload_outlined)));
      expect(icon, isNotNull);
      await tester.tap(badge);
      await tester.pumpAndSettle();
      expect(find.text('الحصص غير المرسلة'), findsOneWidget);
    });

    for (final admin in [false, true]) {
      testWidgets('${admin ? 'admin' : 'teacher'}: the pill stays in the middle with and without unsent saves', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        FakeBackend backend() => admin ? _admin() : _teacher(_one);
        await startHome(tester, backend());
        expect(find.byKey(const Key('outboxBadge')), findsNothing);
        expect(tester.getCenter(find.byKey(HomeHeader.pillKey)).dx, moreOrLessEquals(180, epsilon: 0.5));

        await tester.pumpWidget(const SizedBox());
        await startHome(tester, backend(), overrides: [await outboxWith(tester, OutboxStatus.pending)]);
        final badge = _inHeader(find.byKey(const Key('outboxBadge')));
        expect(badge, findsOneWidget);
        expect(tester.getCenter(find.byKey(HomeHeader.pillKey)).dx, moreOrLessEquals(180, epsilon: 0.5));
        // Beside the bell, on the end side (left in Arabic).
        final bell = tester.getRect(find.byKey(StaffHomeHeader.bellKey));
        expect(tester.getRect(badge).center.dx, greaterThan(bell.center.dx));
        expect(tester.getRect(badge).center.dx, lessThan(180));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a teacher who is admin has settings and «طالب جديد» on the first frame', (tester) async {
      await startHome(tester, _teacher(_one, roles: ['ADMIN', 'TEACHER']), settle: false);
      // Frame by frame until the home shows: on that very frame, all is there.
      for (var i = 0; i < 300 && find.byType(TeacherHomeView).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(find.byType(TeacherHomeView), findsOneWidget);
      expect(find.byKey(StaffHomeHeader.settingsKey), findsOneWidget);
      expect(find.byKey(HomeActionKeys.newStudent), findsOneWidget);
      expect(find.byKey(HomeActionKeys.record), findsOneWidget);
      await settleHome(tester);
    });

    testWidgets('a refused save shows on the admin header in the error color', (tester) async {
      await startHome(tester, _admin(), overrides: [await outboxWith(tester, OutboxStatus.failed)]);
      final badge = _inHeader(find.byKey(const Key('outboxBadge')));
      expect(badge, findsOneWidget);
      expect(find.descendant(of: badge, matching: find.byIcon(Icons.cloud_off_outlined)), findsOneWidget);
    });
  });

  group('figure', () {
    testWidgets('recorded today out of expected, with its label, in the header', (tester) async {
      await startHome(tester, staffBackend(home: homeJson(teacher: teacherSectionJson(recordedTodayCount: 2, expectedTodayCount: 3))));
      expect(_inHeader(find.text('2 من 3')), findsOneWidget);
      expect(_inHeader(find.text('حصص مسجّلة اليوم')), findsOneWidget);
    });

    testWidgets('nothing expected: «لا حلقات اليوم» alone', (tester) async {
      await startHome(tester, staffBackend(home: homeJson(teacher: teacherSectionJson(expectedTodayCount: 0))));
      expect(_inHeader(find.text('لا حلقات اليوم')), findsOneWidget);
      expect(_inHeader(find.text('حصص مسجّلة اليوم')), findsNothing);
    });

    testWidgets('the other figures of the teacher are in one row under the header', (tester) async {
      await startHome(tester, staffBackend());
      final row = find.byKey(const Key('homeFigures'));
      final header = tester.getRect(find.byType(HomeHeader));
      expect(tester.getRect(row).top, greaterThan(header.bottom));
      for (final t in ['91٪', '4٪', 'الحضور (7 أيام)', '24', 'أحزاب جديدة (الشهر)', '1', 'يحتاجون متابعة']) {
        expect(find.descendant(of: row, matching: find.text(t)), findsOneWidget, reason: t);
      }
      expect(find.descendant(of: row, matching: find.byIcon(Icons.arrow_drop_up)), findsOneWidget);
    });

    testWidgets('the change is said in words and drawn by an icon in its tone', (tester) async {
      final handle = tester.ensureSemantics();
      await startHome(tester, staffBackend(home: homeJson(teacher: teacherSectionJson(rate: 0.80, previous: 0.87))));
      final row = find.byKey(const Key('homeFigures'));
      final icon = tester.widget<Icon>(find.descendant(of: row, matching: find.byIcon(Icons.arrow_drop_down)));
      final text = tester.widget<Text>(find.descendant(of: row, matching: find.text('7٪')));
      expect(icon.color, AppPalette.day.bad);
      expect(text.style!.color, AppPalette.day.bad);
      expect(find.bySemanticsLabel(RegExp('انخفاض 7٪')), findsOneWidget);
      handle.dispose();
    });
  });

  group('looks', () {
    setUpAll(loadUiFont);
    const long = 'عبدالرحمنبنعبداللهالمصطفىالأمي';
    const longEn = 'AbdurrahmanibnAbdullahalMustafa';

    FakeBackend longStaff(List<String> roles, String name) {
      final b = staffBackend(
        roles: roles,
        home: homeJson(
          institutionName: name,
          unread: 120,
          teacher: roles.contains('TEACHER')
              ? teacherSectionJson(
                  recordedTodayCount: 12,
                  classCount: 13,
                  classes: [homeClassJson('c1', name, studentCount: 128), homeClassJson('c2', name)],
                  followUp: [followUpJson('s1', name, name)],
                )
              : null,
          admin: roles.contains('ADMIN') ? adminSectionJson(studentCount: 12800, classCount: 999) : null,
        ),
      );
      b.me = {...b.me, 'displayName': '$name $name', 'childrenCount': 1};
      b.children = [childJson('s7', name, name, institutionName: name, className: name)];
      return b;
    }

    for (final night in [false, true]) {
      for (final en in [false, true]) {
        final look = '${night ? 'night' : 'day'} ${en ? 'en' : 'ar'}';
        testWidgets('$look: every home fits 360 dp at 1.3 with long names', (tester) async {
          tester.view.physicalSize = const Size(360, 740);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final name = en ? longEn : long;
          for (final (backend, iid) in [
            (longStaff(['TEACHER'], name), 'i1'),
            (longStaff(['ADMIN', 'TEACHER'], name), 'i1'),
            (longStaff(['ADMIN'], name), 'i1'),
            (
              parentBackend([childJson('s1', name, name, institutionName: name, className: name)], displayName: name),
              null,
            ),
          ]) {
            await tester.pumpWidget(const SizedBox());
            await startHome(tester, backend, iid: iid, night: night, locale: Locale(en ? 'en' : 'ar'));
            expect(tester.takeException(), isNull);
            expect(find.byType(HomeHeader), findsOneWidget);
            for (var i = 0; i < 8; i++) {
              await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
          }
        });
      }
    }

    testWidgets('the header starts at the top of the screen, under the status bar', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 40);
      addTearDown(tester.view.reset);
      await startHome(tester, staffBackend(), night: true);
      expect(tester.getTopLeft(find.byKey(HomeHeader.groundKey)), Offset.zero);
      expect(tester.getRect(find.byKey(HomeHeader.pillKey)).top, greaterThanOrEqualTo(40));
      // It scrolls away with the page.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(HomeHeader.groundKey)).dy, lessThan(-100));
    });

    testWidgets('pull to refresh fetches the home again, its indicator below the status bar', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 40);
      addTearDown(tester.view.reset);
      final backend = staffBackend();
      await startHome(tester, backend);
      final before = backend.callsTo('/api/v1/institutions/i1/home').length;
      expect(tester.widget<RefreshIndicator>(find.byType(RefreshIndicator)).edgeOffset, 40);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 500));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await settleHome(tester);
      expect(backend.callsTo('/api/v1/institutions/i1/home').length, greaterThan(before));
    });
  });

  group('loading and error', () {
    const chosen = {'current_institution_id': 'i1', 'current_institution_user': 'u1'};

    testWidgets('loading shows the header ground over grey rows', (tester) async {
      await startApp(tester, '/', backend: staffBackend(), refreshToken: 'r1', prefs: chosen, settle: false);
      await tester.pump();
      expect(find.byType(HomeHeader), findsOneWidget);
      expect(find.byType(SkeletonList), findsOneWidget);
      expect(find.byType(QuickAction), findsNothing);
      await waitForLoad(tester);
    });

    testWidgets('an error keeps the header ground and a retry, at night without a light block', (tester) async {
      final backend = staffBackend()..failingPaths.add('/api/v1/institutions/i1/home');
      final h = await startApp(
        tester,
        '/',
        backend: backend,
        refreshToken: 'r1',
        prefs: {...chosen, 'app_theme': 'night'},
      );
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await tester.pump(const Duration(seconds: 10));
      }
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('retry')), findsOneWidget);
      expect(find.byType(HomeHeader), findsOneWidget);
      final night = AppPalette.night;
      expect(Theme.of(tester.element(find.byType(HomeHeader))).colorScheme.surface, night.card);
      final light = <Color>{AppPalette.day.page, AppPalette.day.card, AppPalette.day.cardSoft};
      for (final m in tester.widgetList<Material>(find.byType(Material))) {
        expect(light.contains(m.color), isFalse, reason: '${m.color}');
      }

      backend.failingPaths.clear();
      await tester.tap(find.byKey(const Key('retry')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherHomeView), findsOneWidget);
      expect(h.location, '/');
    });
  });
}
