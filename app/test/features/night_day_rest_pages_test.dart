import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/app_list_row.dart';
import 'package:school_followup/core/ui/app_logo.dart';
import 'package:school_followup/core/ui/form_card.dart';
import 'package:school_followup/core/ui/grouped_card.dart';
import 'package:school_followup/core/ui/large_title_page.dart';
import 'package:school_followup/core/ui/tokens.dart';
import 'package:school_followup/core/ui/topic_disc.dart';
import 'package:school_followup/features/auth/presentation/google_button.dart';
import 'package:school_followup/features/institutions/presentation/prayer_settings_card.dart';
import 'package:school_followup/features/institutions/presentation/settings_page.dart';
import 'package:school_followup/core/time/institution_today.dart';
import 'package:school_followup/features/roster/data/roster_repository.dart';

import '../core/fake_backend.dart';
import '../core/ui/ui_matrix.dart';
import 'children/children_fixtures.dart';
import 'home/home_fixtures.dart' hide settleHome;
import 'notifications/notifications_fixtures.dart' show notificationJson;
import '../l10n/main_screens.dart' show loadUiFont;
import 'auth/auth_harness.dart';

/// The pages of Task 6 (more, institutions, settings, members, notifications,
/// children, parents, classes, sign-in) in both themes and both directions.

Future<Harness> _open(
  WidgetTester tester,
  String path, {
  FakeBackend? backend,
  bool night = false,
  bool en = false,
  Size size = const Size(400, 2400),
  double scale = 1,
  bool signedIn = true,
  Map<String, Object> prefs = const {},
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final b = backend ?? FakeBackend();
  if (en) b.me = {...b.me, 'locale': 'en'};
  final h = await startApp(
    tester,
    path,
    backend: b,
    refreshToken: signedIn ? 'r1' : null,
    prefs: {
      'app_language': en ? 'en' : 'ar',
      'app_theme': night ? 'night' : 'day',
      if (signedIn) ...{'current_institution_id': 'i1', 'current_institution_user': 'u1'},
      ...prefs,
    },
    overrides: [clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 21, 9))],
  );
  await waitForLoad(tester);
  return h;
}

const _long = 'عبدالرحمنبنعبداللهالمصطفىالأمي';
const _longEn = 'AbdurrahmanibnAbdullahalMustafa';

/// An admin and teacher of i1 (also a parent) where every name is long.
FakeBackend _longStaff(String name) {
  final b = FakeBackend()..me = {...FakeBackend.meJson, 'childrenCount': 1, 'displayName': '$name $name'};
  b.institutions[0] = {...b.institutions[0], 'name': '$name $name', 'roles': ['ADMIN', 'TEACHER']};
  b.classes[0] = {...b.classes[0], 'name': '$name $name'};
  b.members[0] = {...b.members[0], 'displayName': '$name $name', 'email': '${_longEn.toLowerCase()}@example.com'};
  b.invitations.add({
    'id': 'inv1',
    'email': '${_longEn.toLowerCase()}.${_longEn.toLowerCase()}@example.com',
    'role': 'ADMIN',
    'expiresAt': '2027-01-01T00:00:00.000Z',
  });
  b.linkedParents.add({
    'userId': 'u7',
    'displayName': '$name $name',
    'email': '${_longEn.toLowerCase()}@example.com',
    'relation': 'GUARDIAN',
    'createdAt': '2026-01-01T00:00:00.000Z',
  });
  return b;
}

/// A parent with a long-named child and a long notification.
FakeBackend _longParent(String name) => parentBackend([childJson('s1', name, name)])
  ..notifications = [
    notificationJson('n1', createdAt: DateTime.utc(2026, 12, 21), title: '$name $name', body: '$name ' * 8),
    notificationJson('n2', createdAt: DateTime.utc(2026, 12, 20), title: name, read: true),
  ];

Finder _in(String key, Finder f) => find.descendant(of: find.byKey(Key(key)), matching: f);

Topic _topicOf(WidgetTester tester, String key) => tester.widget<TopicDisc>(_in(key, find.byType(TopicDisc))).topic;

void main() {
  setUpAll(loadUiFont);

  group('«المزيد»', () {
    testWidgets('large title, grouped rows with discs, sign-out alone and last in the bad color', (tester) async {
      await _open(tester, '/more');
      expect(find.byType(LargeTitlePage), findsOneWidget);
      expect(_topicOf(tester, 'moreInstitutions'), Topic.classes);
      expect(_topicOf(tester, 'morePrayerTimes'), Topic.prayerTimes);
      expect(_topicOf(tester, 'moreLanguage'), Topic.language);
      expect(find.text('الولاية وتصحيح الأوقات'), findsOneWidget);
      final order = ['moreInstitutions', 'morePrayerTimes', 'moreSettings', 'moreLanguage', 'moreTheme', 'moreLogout'];
      final tops = [for (final k in order) tester.getTopLeft(find.byKey(Key(k))).dy];
      expect(tops, [...tops]..sort());
      // Sign-out: a card of its own, its title in the bad color.
      final logoutCard = find.ancestor(of: find.byKey(const Key('moreLogout')), matching: find.byType(GroupedCard));
      expect(find.descendant(of: logoutCard, matching: find.byType(TopicDisc)), findsNothing);
      expect(tester.widget<GroupedCard>(logoutCard).children, hasLength(1));
      final title = tester.widget<Text>(_in('moreLogout', find.text('تسجيل الخروج')));
      expect(title.style?.color, AppPalette.day.bad);
    });

    testWidgets('prayer times: admins only, one tap to the prayer card', (tester) async {
      await _open(tester, '/more', size: const Size(360, 740));
      await tester.tap(find.byKey(const Key('morePrayerTimes')));
      await waitForLoad(tester);
      expect(find.byType(SettingsPage), findsOneWidget);
      final card = find.byKey(const Key('prayerSettings'));
      expect(card, findsOneWidget);
      // At the top of the screen, under the bar.
      expect(tester.getTopLeft(card).dy, lessThan(200));
      expect(find.byType(PrayerSettingsCard).hitTestable(), findsOneWidget);

      // A teacher of i2: no prayer times row.
      await tester.pumpWidget(const SizedBox());
      await _open(tester, '/more', prefs: {'current_institution_id': 'i2'});
      expect(find.byKey(const Key('morePrayerTimes')), findsNothing);
      expect(find.byKey(const Key('moreSettings')), findsNothing);
    });
  });

  group('institutions', () {
    testWidgets('one grouped card of institutions, children first with the parents disc', (tester) async {
      final b = FakeBackend()..me = {...FakeBackend.meJson, 'childrenCount': 1};
      await _open(tester, '/institutions', backend: b);
      expect(find.byType(LargeTitlePage), findsOneWidget);
      expect(_topicOf(tester, 'myChildren'), Topic.parents);
      final cards = find.byType(GroupedCard);
      expect(cards, findsNWidgets(2));
      expect(find.descendant(of: cards.last, matching: find.byKey(const Key('institution-i1'))), findsOneWidget);
      expect(find.descendant(of: cards.last, matching: find.byKey(const Key('institution-i2'))), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('myChildren'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('institution-i1'))).dy),
      );
      // The home after sign-in has no way back.
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('pushed from «المزيد» it has a way back', (tester) async {
      await _open(tester, '/more');
      await tester.tap(find.byKey(const Key('moreInstitutions')));
      await waitForLoad(tester);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('moreLogout')), findsOneWidget);
    });
  });

  group('members', () {
    testWidgets('members and invitations in grouped cards, the invite form in a card', (tester) async {
      final b = FakeBackend()
        ..invitations.add({
          'id': 'inv1',
          'email': 'new@example.com',
          'role': 'TEACHER',
          'expiresAt': '2027-01-01T00:00:00Z',
          'createdAt': '2026-12-01T00:00:00Z',
        });
      await _open(tester, '/i/i1/members', backend: b);
      expect(find.byType(LargeTitlePage), findsOneWidget);
      final cards = find.byType(GroupedCard);
      expect(cards, findsNWidgets(2));
      expect(find.descendant(of: cards.first, matching: find.byType(AppListRow)), findsNWidgets(2));
      expect(find.descendant(of: cards.last, matching: find.byKey(const Key('revoke-inv1'))), findsOneWidget);
      expect(find.ancestor(of: find.byKey(const Key('inviteSend')), matching: find.byType(FormCard)), findsOneWidget);
    });
  });

  group('lists', () {
    testWidgets('notifications: large title, «mark all» in the bar, unread with a dot and bold', (tester) async {
      await _open(tester, '/notifications', backend: _longParent('يوسف'));
      expect(find.byType(LargeTitlePage), findsOneWidget);
      expect(find.byKey(const Key('markAllRead')), findsOneWidget);
      expect(find.byKey(const Key('unreadDot-n1')), findsOneWidget);
      expect(find.byKey(const Key('unreadDot-n2')), findsNothing);
      final unread = tester.widget<Text>(_in('notification-n1', find.text('يوسف يوسف')));
      expect(unread.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('classes: each class and its two actions share one card', (tester) async {
      await _open(tester, '/i/i1/classes');
      expect(find.byType(LargeTitlePage), findsOneWidget);
      final card = find.ancestor(of: find.byKey(const Key('class-c1')), matching: find.byType(GroupedCard));
      expect(find.descendant(of: card, matching: find.byKey(const Key('record-c1'))), findsOneWidget);
      expect(find.descendant(of: card, matching: find.byKey(const Key('overview-c1'))), findsOneWidget);
      expect(tester.widget<AppListRow>(find.byKey(const Key('class-c1'))).avatarText, isNotNull);
    });

    for (final en in [false, true]) {
      final lang = en ? 'English' : 'Arabic';
      testWidgets('classes, $lang: the two buttons of a card hold one line each at 360 dp, 1.0', (tester) async {
        await _open(tester, '/i/i1/classes', en: en, size: const Size(360, 2000));
        for (final key in ['record-c1', 'overview-c1']) {
          final label = find.descendant(of: find.byKey(Key(key)), matching: find.byType(RichText)).last;
          final paragraph = tester.renderObject<RenderParagraph>(label);
          final line = paragraph.getFullHeightForCaret(const TextPosition(offset: 0));
          expect(paragraph.size.height, lessThan(1.5 * line), reason: '$key on one line');
        }
      });

      testWidgets('classes, $lang: at 1.3 the two buttons may wrap but cut nothing', (tester) async {
        await _open(tester, '/i/i1/classes', en: en, size: const Size(360, 2000), scale: 1.3);
        expect(tester.takeException(), isNull);
        for (final key in ['record-c1', 'overview-c1']) {
          final button = find.byKey(Key(key));
          final label = find.descendant(of: button, matching: find.byType(RichText)).last;
          final paragraph = tester.renderObject<RenderParagraph>(label);
          expect(paragraph.didExceedMaxLines, isFalse, reason: key);
          final box = tester.getRect(button);
          final text = tester.getRect(label);
          expect(box.contains(text.topLeft) && box.contains(text.bottomRight - const Offset(0.01, 0.01)), isTrue,
              reason: '$key: $text inside $box');
        }
      });
    }

    testWidgets('children and parents under a large title', (tester) async {
      await _open(tester, '/children', backend: _longParent('يوسف'));
      expect(find.byType(LargeTitlePage), findsOneWidget);
      expect(find.byKey(const Key('childCard-s1')), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _open(tester, '/i/i1/students/s1/parents', backend: _longStaff('أحمد'));
      expect(find.byType(LargeTitlePage), findsOneWidget);
      expect(
        find.ancestor(of: find.byKey(const Key('parent-u7')), matching: find.byType(GroupedCard)),
        findsOneWidget,
      );
    });
  });

  testWidgets('English, 360 dp, 1.3: the travelling title never runs under «Mark all as read»', (tester) async {
    await _open(tester, '/notifications', backend: _longParent('يوسف'), en: true, size: const Size(360, 740), scale: 1.3);
    final button = tester.getRect(find.byKey(const Key('markAllRead')));
    // The large title: in the screen title's size (the bar's and the tab's are smaller).
    final large = find.byWidgetPredicate(
      (w) => w is Text && w.data == 'Notifications' && w.style?.fontSize == AppType.screenTitle.fontSize,
    );
    for (var step = 0; step < 16; step++) {
      if (large.evaluate().isNotEmpty) {
        final title = tester.getRect(large);
        // What can be seen of it: inside its clip.
        final clip = tester.getRect(find.ancestor(of: large, matching: find.byType(ClipRect)).first);
        final seen = title.intersect(clip);
        final opacity = tester.widget<Opacity>(find.ancestor(of: large, matching: find.byType(Opacity)).first).opacity;
        final overlap = seen.intersect(button);
        expect(
          opacity == 0 || overlap.width <= 0 || overlap.height <= 0,
          isTrue,
          reason: 'step $step: title $seen meets the button $button',
        );
      }
      tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(8.0 * (step + 1));
      await tester.pump();
    }
  });

  group('settings', () {
    testWidgets('the institution form and the prayer times are two cards', (tester) async {
      await _open(tester, '/i/i1/settings');
      expect(find.byType(LargeTitlePage), findsOneWidget);
      expect(find.byType(FormCard), findsNWidgets(2));
      expect(find.descendant(of: find.byType(FormCard).first, matching: find.byKey(const Key('name'))), findsOneWidget);
      expect(find.descendant(of: find.byType(FormCard).first, matching: find.byKey(const Key('submit'))), findsOneWidget);
      expect(find.descendant(of: find.byType(FormCard).last, matching: find.byKey(const Key('prayerSave'))), findsOneWidget);
    });
  });

  group('sign-in pages', () {
    for (final night in [false, true]) {
      testWidgets('${night ? 'night' : 'day'}: the band is the header gradient, the form a card under it', (tester) async {
        await _open(tester, '/login', night: night, signedIn: false);
        final band = tester.widget<Container>(find.byKey(const Key('authBrandBand')));
        final p = night ? AppPalette.night : AppPalette.day;
        expect(((band.decoration! as BoxDecoration).gradient! as LinearGradient).colors, [p.headerFrom, p.headerTo]);
        expect(tester.widget<BrandLockup>(find.byType(BrandLockup)).variant, AppLogoVariant.onTeal);
        final card = tester.widget<Container>(find.byKey(const Key('authCard')));
        expect((card.decoration! as BoxDecoration).color, p.card);
      });
    }

    testWidgets('login fits 360×640 at 1.0: the sign-in button is on screen without scrolling', (tester) async {
      tester.view.padding = const FakeViewPadding(top: 24);
      await _open(tester, '/login', signedIn: false, size: const Size(360, 640));
      expect(tester.getRect(find.byKey(const Key('submit'))).bottom, lessThanOrEqualTo(640));
      expect(find.byKey(const Key('submit')).hitTestable(), findsOneWidget);
    });

    for (final look in looks) {
      testWidgets("${look.name}: the native Google button wears the app's outlined style, no Google colours", (
        tester,
      ) async {
        await tester.pumpWidget(lookHost(look, Scaffold(body: Center(child: GoogleNativeButton(onPressed: () {})))));
        final button = tester.widget<OutlinedButton>(find.byKey(const Key('google')));
        final style = button.style!;
        expect(style.backgroundColor, isNull);
        expect(style.foregroundColor, isNull);
        expect(style.side, isNull);
        final material = tester.widget<Material>(
          find.descendant(of: find.byKey(const Key('google')), matching: find.byType(Material)),
        );
        expect(material.color, anyOf(isNull, Colors.transparent));
        expect(material.shape, isA<StadiumBorder>().having((b) => b.side.color, 'outline', look.palette.controlLine));
        expect(tester.getSize(find.byKey(const Key('google'))).height, greaterThanOrEqualTo(AppSize.minTouch));
      });
    }
  });

  group('every page of this task in four looks at 360 dp and 1.3 with long names', () {
    for (final night in [false, true]) {
      for (final en in [false, true]) {
        final look = '${night ? 'night' : 'day'} ${en ? 'en' : 'ar'}';
        testWidgets(look, (tester) async {
          final name = en ? _longEn : _long;
          Future<void> through(String path, FakeBackend? b, String shown, {bool signedIn = true}) async {
            await tester.pumpWidget(const SizedBox());
            await _open(
              tester,
              path,
              backend: b,
              night: night,
              en: en,
              size: const Size(360, 740),
              scale: 1.3,
              signedIn: signedIn,
            );
            expect(tester.takeException(), isNull, reason: path);
            expect(find.byKey(Key(shown), skipOffstage: false), findsWidgets, reason: path);
            final page = tester.element(find.byType(Scaffold).last);
            expect(Theme.of(page).brightness, night ? Brightness.dark : Brightness.light, reason: path);
            expect(Directionality.of(page), en ? TextDirection.ltr : TextDirection.rtl, reason: path);
            for (var i = 0; i < 6; i++) {
              await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: '$path after ${i + 1} scrolls');
            }
          }

          await through('/more', _longStaff(name), 'moreLogout');
          await through('/institutions', _longStaff(name), 'institution-i1');
          await through('/institutions/new', _longStaff(name), 'submit');
          await through('/i/i1/settings', _longStaff(name), 'prayerSettings');
          await through('/i/i1/members', _longStaff(name), 'invitation-inv1');
          await through('/i/i1/classes', _longStaff(name), 'class-c1');
          await through('/i/i1/students/s1/parents', _longStaff(name), 'parent-u7');
          await through(
            '/i/i1/follow-up',
            staffBackend(home: homeJson(teacher: teacherSectionJson(followUp: [followUpJson('s1', name, name)]))),
            'followUp-s1',
          );
          await through('/i/i1/classes/c1/students/new', _longStaff(name), 'studentSave');
          await through('/children', _longParent(name), 'childCard-s1');
          await through('/notifications', _longParent(name), 'unreadDot-n1');
          for (final (path, shown) in [
            ('/login', 'submit'),
            ('/register', 'submit'),
            ('/forgot', 'submit'),
            ('/reset-password?token=t1', 'submit'),
            ('/invitations/tok1', 'authCard'),
          ]) {
            await through(path, null, shown, signedIn: false);
          }
          await through('/offline', FakeBackend()..refreshNetworkError = true, 'offlineRetry');
        });
      }
    }
  });

  group('the keyboard reveals a focused field under a large title', () {
    // Page, its last text field, its save button.
    for (final (path, field, save) in [
      ('/i/i1/classes/c1/students/new', 'lastName', 'studentSave'),
      ('/i/i1/members', 'inviteEmail', 'inviteSend'),
      ('/institutions/new', 'interval', 'submit'),
      ('/i/i1/settings', 'interval', 'submit'),
    ]) {
      testWidgets('$path: $field', (tester) async {
        const height = 740.0;
        const keyboard = 300.0;
        await _open(tester, path, size: const Size(360, height));
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard * tester.view.devicePixelRatio);
        await tester.showKeyboard(find.byKey(Key(field)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final rect = tester.getRect(find.byKey(Key(field)));
        // Under the pinned bar (no status bar here), above the keyboard.
        expect(rect.top, greaterThanOrEqualTo(AppSize.titleBar), reason: 'under the bar: $rect');
        expect(rect.bottom, lessThanOrEqualTo(height - keyboard), reason: 'under the keyboard: $rect');
        expect(find.byKey(Key(field)).hitTestable(), findsOneWidget);

        await tester.ensureVisible(find.byKey(Key(save)));
        await tester.pumpAndSettle();
        final button = tester.getRect(find.byKey(Key(save)));
        expect(button.top, greaterThanOrEqualTo(AppSize.titleBar), reason: 'save under the bar: $button');
        expect(button.bottom, lessThanOrEqualTo(height - keyboard), reason: 'save under the keyboard: $button');
      });
    }
  });

  group('error blocks grow to fit', () {
    for (final what in ['members', 'invitations']) {
      testWidgets('failed $what show their error and retry whole at 360 dp', (tester) async {
        final b = FakeBackend()..forcedProblems['GET /api/v1/institutions/i1/$what'] = (status: 500, detail: 'boom');
        await _open(tester, '/i/i1/members', backend: b, size: const Size(360, 2000));
        expect(find.byKey(const Key('retry')), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a failed class list in the move sheet shows its error and retry whole at 360 dp', (tester) async {
      final b = FakeBackend();
      final h = await _open(tester, '/i/i1/classes/c1', backend: b, size: const Size(360, 2000));
      await tester.tap(find.byKey(const Key('studentMenu-s1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('move-s1')));
      await tester.pumpAndSettle();
      b.forcedProblems['GET /api/v1/institutions/i1/classes'] = (status: 500, detail: 'boom');
      h.container.invalidate(classesProvider('i1'));
      await waitForLoad(tester);
      expect(find.byKey(const Key('moveConfirm')), findsOneWidget);
      expect(find.byKey(const Key('retry')), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });
}
