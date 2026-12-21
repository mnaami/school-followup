import 'package:flutter/material.dart';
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

    test("Google's button: its light colors by day, its dark ones at night, all readable", () {
      final day = googleButtonColors(Brightness.light);
      final night = googleButtonColors(Brightness.dark);
      expect(day.fill, const Color(0xFFFFFFFF));
      expect(night.fill, const Color(0xFF131314));
      for (final (c, ground) in [(day, AppPalette.day.card), (night, AppPalette.night.card)]) {
        expect(contrastRatio(c.text, c.fill), greaterThanOrEqualTo(4.5));
        expect(contrastRatio(c.line, ground), greaterThanOrEqualTo(3));
      }
    });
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
