import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  setUpAll(loadUiFont);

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
