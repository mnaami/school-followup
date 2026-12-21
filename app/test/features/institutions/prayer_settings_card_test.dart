import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/home/data/home_repository.dart';
import 'package:school_followup/features/roster/data/roster_repository.dart';

import '../../core/fake_backend.dart';
import '../auth/auth_harness.dart';
import '../roster/schedule_fixtures.dart';

const _path = '/api/v1/institutions/i1/prayer-settings';
Finder _k(String key) => find.byKey(Key(key));

Future<Harness> _open(
  WidgetTester tester,
  FakeBackend b, {
  Size size = const Size(400, 1700),
  double textScale = 1,
  String language = 'ar',
}) => openAt(tester, '/i/i1/settings', b, size: size, textScale: textScale, language: language);

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_k(key));
  await tester.pumpAndSettle();
  await tester.tap(_k(key));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadUiFont);

  testWidgets('a wilaya is found by Arabic name, Latin name or code', (tester) async {
    await _open(tester, scheduleBackend([], wilaya: null));
    expect(textIn(tester, _k('wilaya')), contains('غير محدَّدة'));
    await _tap(tester, 'wilaya');
    for (final (query, found) in [
      ('ادرار', '01'), // without the hamza
      ('وهر', '31'),
      ('bejaia', '06'), // without the accents
      ('ORAN', '31'),
      ('16', '16'),
      ('algiers', '16'),
      ('Alger', '16'), // the French spelling stays findable
    ]) {
      await tester.enterText(_k('wilayaSearch'), query);
      await tester.pumpAndSettle();
      expect(find.byType(ListTile), findsOneWidget, reason: query);
      expect(_k('wilaya-$found'), findsOneWidget, reason: query);
    }
    await tester.enterText(_k('wilayaSearch'), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد ولاية مطابقة'), findsOneWidget);
    await tester.enterText(_k('wilayaSearch'), 'oran');
    await tester.pumpAndSettle();
    await _tap(tester, 'wilaya-31');
    expect(textIn(tester, _k('wilaya')), contains('وهران'));
    expect(find.text('بيانات المواقع: © مساهمو OpenStreetMap'), findsOneWidget);
  });

  testWidgets('wilaya and corrections are saved apart from the institution', (tester) async {
    final h = await _open(tester, scheduleBackend([], wilaya: null));
    await _tap(tester, 'wilaya');
    await _tap(tester, 'wilaya-16');
    for (var i = 0; i < 5; i++) {
      await _tap(tester, 'later-MAGHRIB');
    }
    await _tap(tester, 'earlier-FAJR');
    expect(textIn(tester, _k('correction-MAGHRIB')), '+5 د');
    expect(textIn(tester, _k('correction-FAJR')), '−1 د');
    expect(textIn(tester, _k('correction-ISHA')), '0 د');
    await tapAndWait(tester, _k('prayerSave'));

    expect(putsTo(h.backend, _path), [
      {
        'wilaya': '16',
        'corrections': {'FAJR': -1, 'DHUHR': 0, 'ASR': 0, 'MAGHRIB': 5, 'ISHA': 0},
      },
    ]);
    expect(putsTo(h.backend, '/api/v1/institutions/i1'), isEmpty);
    expect(find.text('تم حفظ أوقات الصلاة'), findsOneWidget);
    expect(find.text('تم حفظ الإعدادات'), findsNothing);
  });

  testWidgets('the wilaya can be cleared, the corrections stay', (tester) async {
    final b = scheduleBackend([]);
    b.prayerSettings = {
      'wilaya': '16',
      'corrections': {'FAJR': 3, 'DHUHR': 0, 'ASR': 0, 'MAGHRIB': 0, 'ISHA': 0},
    };
    final h = await _open(tester, b);
    expect(textIn(tester, _k('wilaya')), contains('الجزائر'));
    await _tap(tester, 'wilayaClear');
    expect(textIn(tester, _k('wilaya')), contains('غير محدَّدة'));
    await tapAndWait(tester, _k('prayerSave'));
    final body = putsTo(h.backend, _path).single;
    expect(body['wilaya'], isNull);
    expect((body['corrections']! as Map)['FAJR'], 3);
  });

  testWidgets('corrections stop at 15 minutes either way', (tester) async {
    final b = scheduleBackend([]);
    b.prayerSettings = {
      'wilaya': '16',
      'corrections': {'FAJR': 14, 'DHUHR': -14, 'ASR': 0, 'MAGHRIB': 0, 'ISHA': 0},
    };
    await _open(tester, b);
    bool enabled(String key) => tester.widget<IconButton>(_k(key)).onPressed != null;
    await _tap(tester, 'later-FAJR');
    expect(textIn(tester, _k('correction-FAJR')), '+15 د');
    expect((enabled('later-FAJR'), enabled('earlier-FAJR')), (false, true));
    await _tap(tester, 'earlier-DHUHR');
    expect(textIn(tester, _k('correction-DHUHR')), '−15 د');
    expect((enabled('later-DHUHR'), enabled('earlier-DHUHR')), (true, false));
  });

  testWidgets('saving refreshes the classes and the homes', (tester) async {
    final h = await _open(tester, scheduleBackend([slot(7, prayer('MAGHRIB'))]));
    final classes = h.container.listen(classesProvider('i1'), (_, _) {});
    final home = h.container.listen(staffHomeProvider('i1'), (_, _) {});
    addTearDown(classes.close);
    addTearDown(home.close);
    await waitForLoad(tester);
    int gets(String end) => h.backend.calls.where((c) => c.method == 'GET' && c.path.endsWith(end)).length;
    final before = (gets('/i1/classes'), gets('/i1/home'));
    await tapAndWait(tester, _k('prayerSave'));
    expect((gets('/i1/classes'), gets('/i1/home')), (before.$1 + 1, before.$2 + 1));
  });

  testWidgets('when the card fails to load, the institution still saves; retry loads it', (tester) async {
    final b = scheduleBackend([])..failingPaths.add('/api/v1/wilayas');
    final h = await _open(tester, b);
    expect(_k('prayerSave'), findsNothing);
    final card = _k('prayerSettings');
    expect(find.descendant(of: card, matching: _k('retry')), findsOneWidget);

    await tester.enterText(_k('name'), 'مسجد الفرقان');
    await tapAndWait(tester, _k('submit'));
    expect(putsTo(h.backend, '/api/v1/institutions/i1').single['name'], 'مسجد الفرقان');

    b.failingPaths.clear();
    await _tap(tester, 'retry');
    await waitForLoad(tester);
    expect(_k('prayerSave'), findsOneWidget);
    expect(textIn(tester, _k('wilaya')), contains('الجزائر'));
  });

  testWidgets('a failed save keeps the choices and says why', (tester) async {
    final b = scheduleBackend([])..forcedProblems['PUT $_path'] = (status: 403, detail: 'Forbidden');
    await _open(tester, b);
    await _tap(tester, 'later-ASR');
    await tapAndWait(tester, _k('prayerSave'));
    expect(find.descendant(of: _k('prayerSettings'), matching: _k('formError')), findsOneWidget);
    expect(textIn(tester, _k('correction-ASR')), '+1 د');
    expect(find.text('تم حفظ الإعدادات'), findsNothing);
  });

  testWidgets('steppers are 48 dp and named for a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, scheduleBackend([]));
    for (final key in ['wilaya', 'wilayaClear', 'earlier-FAJR', 'later-ISHA', 'prayerSave']) {
      final size = tester.getSize(_k(key));
      expect(size.height, greaterThanOrEqualTo(48), reason: key);
      expect(size.width, greaterThanOrEqualTo(48), reason: key);
    }
    expect(find.byTooltip('تقديم الفجر دقيقة واحدة'), findsOneWidget);
    expect(find.byTooltip('تأخير العشاء دقيقة واحدة'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  for (final language in ['ar', 'en']) {
    testWidgets('fits at 360 dp and 1.3 text scale ($language)', (tester) async {
      await _open(
        tester,
        scheduleBackend([], locale: language),
        size: const Size(360, 640),
        textScale: 1.3,
        language: language,
      );
      await tester.ensureVisible(_k('prayerSave'));
      await tester.pumpAndSettle();
      expect(textIn(tester, _k('wilaya')), contains(language == 'ar' ? 'الجزائر' : 'Algiers'));
      await _tap(tester, 'wilaya');
      expect(tester.takeException(), isNull);
    });
  }
}
