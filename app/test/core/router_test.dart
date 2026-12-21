import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:school_followup/app.dart';
import 'package:school_followup/core/api.dart';
import 'package:school_followup/core/auth/auth_controller.dart';
import 'package:school_followup/core/auth/token_store.dart';
import 'package:school_followup/core/storage/local_db.dart';
import 'package:sembast/sembast_memory.dart' show databaseFactoryMemory;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_followup/core/retry_policy.dart';
import 'package:school_followup/core/ui/app_logo.dart';
import 'package:school_followup/features/home/presentation/admin_home.dart';
import 'package:school_followup/features/home/presentation/follow_up_page.dart';
import 'package:school_followup/features/home/presentation/my_children_card.dart';
import 'package:school_followup/features/home/presentation/parent_home.dart';
import 'package:school_followup/features/home/presentation/teacher_home.dart';
import 'package:school_followup/features/children/presentation/child_page.dart';
import 'package:school_followup/features/roster/presentation/class_page.dart';
import 'package:school_followup/features/roster/presentation/classes_page.dart';

import '../features/children/children_fixtures.dart';
import '../features/home/home_fixtures.dart';
import '../features/notifications/notifications_fixtures.dart';
import 'fake_backend.dart';

var _dbCount = 0;

/// A token store whose read never completes, so the session stays restoring.
class _PendingTokenStore implements TokenStore {
  final _never = Completer<String?>();

  @override
  Future<String?> read() => _never.future;

  @override
  Future<void> write(String refreshToken) async {}

  @override
  Future<void> clear() async {}
}

Future<ProviderContainer> _container({
  String? refreshToken,
  Map<String, Object> prefs = const {},
  FakeBackend? backend,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(refreshToken)),
      httpClientAdapterProvider.overrideWithValue(backend ?? FakeBackend()),
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      // The recording page reads the outbox and the Quran cache: in memory here.
      localDbProvider.overrideWithValue(databaseFactoryMemory.openDatabase('router-${_dbCount++}')),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<GoRouter> _start(WidgetTester tester, ProviderContainer container, String location) async {
  // Finish restoring first: the splash spinner would never let pumpAndSettle end.
  await tester.runAsync(() => container.read(authControllerProvider.future));
  final router = container.read(routerProvider);
  router.go(location);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const SchoolFollowupApp()));
  await tester.pumpAndSettle();
  return router;
}

String _loc(GoRouter r) => r.routeInformationProvider.value.uri.toString();

/// Lets the real-async fake calls finish, then settles.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }
}

const _chosenI1 = <String, Object>{'current_institution_id': 'i1', 'current_institution_user': 'u1'};

void main() {
  testWidgets('signedOutRedirectsToLogin', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/i/i1/classes');

    expect(_loc(router), '/login?from=${Uri.encodeComponent('/i/i1/classes')}');
  });

  testWidgets('public routes stay reachable when signed out', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/invitations/tok');
    expect(_loc(router), '/invitations/tok');
    router.go('/reset-password?token=abc');
    await tester.pumpAndSettle();
    expect(_loc(router), '/reset-password?token=abc');
  });

  testWidgets('signedInWithoutInstitutionGoesToInstitutions', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/');

    expect(_loc(router), '/institutions');
  });

  testWidgets('signed in on /login goes to from when safe, else / then the picker', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/login?from=${Uri.encodeComponent('/i/i1/members')}');
    expect(_loc(router), startsWith('/login'));

    await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
    await tester.pumpAndSettle();
    expect(_loc(router), '/i/i1/members');

    // Without a from: `/`, which sends a member with no institution chosen to the picker.
    await tester.pumpWidget(const SizedBox());
    final plain = await _container();
    final again = await _start(tester, plain, '/login');
    await tester.runAsync(() => plain.read(authControllerProvider.notifier).login('a@b.c', 'x'));
    await tester.pumpAndSettle();
    expect(_loc(again), '/institutions');
  });

  testWidgets('an unsafe from is ignored', (tester) async {
    final container = await _container();
    final router = await _start(tester, container, '/login?from=${Uri.encodeComponent('https://evil.example')}');

    await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
    await tester.pumpAndSettle();
    expect(_loc(router), '/institutions');
  });

  testWidgets('a protocol-relative from (//evil.com) and from=/ are not followed', (tester) async {
    for (final from in ['//evil.com', '/']) {
      // Unmount the previous iteration's app so two routers never share a tree.
      await tester.pumpWidget(const SizedBox());
      final container = await _container();
      final router = await _start(tester, container, '/login?from=${Uri.encodeComponent(from)}');
      await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
      await tester.pumpAndSettle();
      expect(_loc(router), '/institutions', reason: 'from=$from');
    }
  });

  testWidgets('verifyEmailRequiresSignIn', (tester) async {
    final signedOut = await _container();
    final router = await _start(tester, signedOut, '/verify-email?token=t1');
    expect(_loc(router), '/login?from=${Uri.encodeComponent('/verify-email?token=t1')}');
  });

  testWidgets('verify-email is reachable when signed in', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/verify-email?token=t1');
    expect(_loc(router), '/verify-email?token=t1');
  });

  testWidgets('logging out sends the user back to /login', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/institutions');
    expect(_loc(router), '/institutions');

    await tester.runAsync(() => container.read(authControllerProvider.notifier).logout());
    await tester.pumpAndSettle();
    expect(_loc(router), startsWith('/login'));
  });

  testWidgets('every task-4 route resolves', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/institutions');
    for (final path in [
      '/i/i1/classes',
      '/i/i1/classes/c1',
      '/i/i1/classes/c1/record',
      '/i/i1/classes/c1/overview',
      '/i/i1/students/s1',
      '/i/i1/members',
      '/i/i1/settings',
      '/invitations/tok',
    ]) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(_loc(router), path);
      expect(find.byType(Scaffold), findsWidgets);
    }
  });

  group('parents', () {
    FakeBackend parent({bool institutions = false}) {
      final b = FakeBackend()..me = {...FakeBackend.meJson, 'childrenCount': 1};
      if (!institutions) b.institutions.clear();
      return b;
    }

    testWidgets('parentOnlyUserLandsOnParentHome', (tester) async {
      final container = await _container(refreshToken: 'r1', backend: parent());
      final router = await _start(tester, container, '/');
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(ParentHomeView), findsOneWidget);
    });

    testWidgets('a parent who signs in lands on /', (tester) async {
      final container = await _container(backend: parent());
      final router = await _start(tester, container, '/login');
      await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
      await tester.pumpAndSettle();
      expect(_loc(router), '/');
    });

    testWidgets('a stored institution still wins over the children', (tester) async {
      final backend = parent(institutions: true)..children = [childJson('s1', 'يوسف', 'بن علي')];
      // A teacher of the stored institution who is also a parent.
      backend.institutions[0] = {...backend.institutions[0], 'roles': ['TEACHER']};
      final container = await _container(
        refreshToken: 'r1',
        backend: backend,
        prefs: {'current_institution_id': 'i1', 'current_institution_user': 'u1'},
      );
      final router = await _start(tester, container, '/');
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(TeacherHomeView), findsOneWidget);
      await tester.scrollUntilVisible(find.byType(MyChildrenCard), 200, scrollable: find.byType(Scrollable).first);
      expect(find.byType(MyChildrenCard), findsOneWidget);
    });

    testWidgets('children routes need only sign-in', (tester) async {
      final signedOut = await _container(backend: parent());
      final router = await _start(tester, signedOut, '/children/s1');
      expect(_loc(router), '/login?from=${Uri.encodeComponent('/children/s1')}');

      await tester.pumpWidget(const SizedBox());
      final container = await _container(refreshToken: 'r1', backend: parent());
      final signedIn = await _start(tester, container, '/children/s1');
      expect(_loc(signedIn), '/children/s1');
      signedIn.go('/children');
      await tester.pumpAndSettle();
      expect(_loc(signedIn), '/children');
    });

    testWidgets('a child opened with go has a back arrow to the children list', (tester) async {
      final backend = parent()..childProgress['s1'] = {};
      final container = await _container(refreshToken: 'r1', backend: backend);
      final router = await _start(tester, container, '/children');
      router.go('/children/s1');
      await tester.pumpAndSettle();
      expect(_loc(router), '/children/s1');
      expect(find.byType(BackButton), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(_loc(router), '/children');
    });
  });

  group('home and navigation shell', () {
    testWidgets('pureParentHomeIsParentHome', (tester) async {
      final backend = parentBackend([childJson('s1', 'يوسف', 'بن علي')]);
      final container = await _container(refreshToken: 'r1', backend: backend);
      final router = await _start(tester, container, '/');
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(ParentHomeView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('memberWithoutChosenInstitutionGoesToPicker', (tester) async {
      final backend = staffBackend()..me = {...FakeBackend.meJson, 'membershipCount': 1};
      final container = await _container(refreshToken: 'r1', backend: backend);
      final router = await _start(tester, container, '/');
      expect(_loc(router), '/institutions');

      await tester.tap(find.text('مسجد الإمام مالك'));
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(TeacherHomeView), findsOneWidget);
    });

    testWidgets('teacherWithInstitutionSeesTeacherHome', (tester) async {
      final container = await _container(refreshToken: 'r1', backend: staffBackend(), prefs: _chosenI1);
      final router = await _start(tester, container, '/');
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(TeacherHomeView), findsOneWidget);
      expect(find.byKey(const Key('recordFab')), findsOneWidget);
    });

    testWidgets('adminOnlySeesAdminHome', (tester) async {
      final backend = staffBackend(roles: ['ADMIN'], home: homeJson(admin: adminSectionJson()));
      final container = await _container(refreshToken: 'r1', backend: backend, prefs: _chosenI1);
      final router = await _start(tester, container, '/');
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(AdminHomeView), findsOneWidget);
      expect(find.byType(TeacherHomeView), findsNothing);
      expect(find.byKey(const Key('recordFab')), findsNothing);
    });

    testWidgets('noMembershipNoChildrenGoesToInstitutions', (tester) async {
      final backend = FakeBackend()..institutions.clear();
      final container = await _container(refreshToken: 'r1', backend: backend);
      final router = await _start(tester, container, '/');
      expect(_loc(router), '/institutions');
    });

    testWidgets('fromIsStillFollowedAfterLogin', (tester) async {
      final container = await _container(backend: staffBackend());
      final target = '/i/i1/classes/c1';
      final router = await _start(tester, container, target);
      expect(_loc(router), '/login?from=${Uri.encodeComponent(target)}');

      await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
      await _settle(tester);
      expect(_loc(router), target);
    });

    testWidgets('restoringShowsBrandSplashWithoutBar', (tester) async {
      final container = await _container(refreshToken: 'r1');
      // The stored token is never read back: the session stays restoring.
      final restoring = ProviderContainer(
        parent: container,
        overrides: [tokenStoreProvider.overrideWithValue(_PendingTokenStore())],
      );
      addTearDown(restoring.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: restoring, child: const SchoolFollowupApp()));
      await tester.pump();
      expect(restoring.read(authControllerProvider).isLoading, isTrue);
      expect(find.byType(BrandSplash), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(minutes: 1));
    });

    testWidgets('homeHasBottomBarDetailDoesNot', (tester) async {
      final backend = staffBackend()..childProgress['s1'] = childProgressJson();
      final container = await _container(refreshToken: 'r1', backend: backend, prefs: _chosenI1);
      final router = await _start(tester, container, '/');
      for (final (path, bar) in [
        ('/', true),
        ('/notifications', true),
        ('/more', true),
        ('/i/i1/classes', true),
        ('/i/i1/classes/c1', false),
        ('/i/i1/classes/c1/record', false),
        ('/children/s1', false),
        ('/', true),
      ]) {
        router.go(path);
        await _settle(tester);
        expect(_loc(router), path);
        expect(find.byType(NavigationBar), bar ? findsOneWidget : findsNothing, reason: path);
      }
    });

    testWidgets('backFromClassReturnsToClassesTab', (tester) async {
      final container = await _container(refreshToken: 'r1', backend: staffBackend(), prefs: _chosenI1);
      final router = await _start(tester, container, '/');
      await _settle(tester);

      await tester.tap(find.byKey(const Key('tab-classes')));
      await _settle(tester);
      expect(_loc(router), '/i/i1/classes');

      await tester.tap(find.text('القسم الأول'));
      await _settle(tester);
      expect(find.byType(ClassPage), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      expect(_loc(router), '/i/i1/classes');
      expect(find.byType(ClassPage), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('followUpRouteResolves', (tester) async {
      final container = await _container(refreshToken: 'r1', backend: staffBackend(), prefs: _chosenI1);
      final router = await _start(tester, container, '/i/i1/follow-up');
      await _settle(tester);
      expect(_loc(router), '/i/i1/follow-up');
      expect(find.byType(FollowUpPage), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('offlineColdStartLandsOnHome', (tester) async {
      final backend = staffBackend()..refreshNetworkError = true;
      final container = await _container(refreshToken: 'r1', backend: backend, prefs: _chosenI1);
      final router = await _start(tester, container, '/');
      expect(_loc(router), startsWith('/offline'));

      backend.refreshNetworkError = false;
      await tester.tap(find.byKey(const Key('offlineRetry')));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(TeacherHomeView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('backFromANotificationReturnsToTheNotificationsTab', (tester) async {
      final backend = notifiedParent([notificationJson('n0', createdAt: DateTime.utc(2026, 12, 19, 8))]);
      final container = await _container(refreshToken: 'r1', backend: backend);
      final router = await _start(tester, container, '/');
      await _settle(tester);

      await tester.tap(find.byKey(const Key('tab-notifications')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('notification-n0')));
      await _settle(tester);
      expect(find.byType(ChildPage), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      expect(_loc(router), '/notifications');
      expect(find.byType(ChildPage), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('aDetailPageReachedByFromGoesHomeOnBack', (tester) async {
      final container = await _container(backend: staffBackend(), prefs: _chosenI1);
      final target = '/i/i1/classes/c1';
      final router = await _start(tester, container, '/login?from=${Uri.encodeComponent(target)}');
      await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
      await _settle(tester);
      expect(_loc(router), target);
      expect(router.canPop(), isFalse, reason: 'nothing under the deep-linked page');

      await tester.tap(find.byType(BackButton));
      await _settle(tester);
      expect(_loc(router), '/');
      expect(find.byType(TeacherHomeView), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('switchingInstitutionDropsThePreviousBranches', (tester) async {
      // An admin of i1 and a teacher of i2.
      final backend = FakeBackend();
      final container = await _container(refreshToken: 'r1', backend: backend, prefs: _chosenI1);
      final router = await _start(tester, container, '/');
      await _settle(tester);
      await tester.tap(find.byKey(const Key('tab-classes')));
      await _settle(tester);
      expect(_loc(router), '/i/i1/classes');

      await tester.tap(find.byKey(const Key('tab-more')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('moreInstitutions')));
      await _settle(tester);
      await tester.tap(find.text('مدرسة الأمل'));
      await _settle(tester);
      expect(_loc(router), '/');
      expect(container.read(currentInstitutionProvider), 'i2');
      expect(
        find.byWidgetPredicate((w) => w is ClassesPage && w.iid == 'i1', skipOffstage: false),
        findsNothing,
        reason: 'the previous institution\'s classes tab is not kept offstage',
      );

      backend.calls.clear();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await _settle(tester);
      await tester.tap(find.byKey(const Key('tab-classes')));
      await _settle(tester);
      expect(_loc(router), '/i/i2/classes');
      expect(backend.calls.where((c) => c.path.startsWith('/api/v1/institutions/i1')), isEmpty);
    });

    testWidgets('aRevokedStoredInstitutionIsForgotten', (tester) async {
      // Still listed (a stale list) but the server no longer knows the member: 404.
      final backend = staffBackend()
        ..forcedProblems['GET /api/v1/institutions/i1/home'] = (status: 404, detail: 'Not found');
      final container = await _container(refreshToken: 'r1', backend: backend, prefs: _chosenI1);
      final router = await _start(tester, container, '/');
      await _settle(tester);
      expect(container.read(currentInstitutionProvider), isNull);
      expect(_loc(router), '/institutions');
      expect(find.byKey(const Key('loadError')), findsNothing);

      // A pure parent whose stored institution is no longer a membership: the parent home.
      await tester.pumpWidget(const SizedBox());
      final parent = parentBackend([childJson('s1', 'يوسف', 'بن علي')]);
      final parentContainer = await _container(refreshToken: 'r1', backend: parent, prefs: _chosenI1);
      final parentRouter = await _start(tester, parentContainer, '/');
      await _settle(tester);
      expect(parentContainer.read(currentInstitutionProvider), isNull);
      expect(_loc(parentRouter), '/');
      expect(find.byType(ParentHomeView), findsOneWidget);
    });
  
    testWidgets('aRevokedStaffParentLandsOnTheParentHome', (tester) async {
      // A teacher of i1 who is also a parent.
      final backend = staffBackend()
        ..me = {...FakeBackend.meJson, 'childrenCount': 1}
        ..children = [childJson('s1', 'يوسف', 'بن علي')];
      final container = await _container(refreshToken: 'r1', backend: backend, prefs: _chosenI1);
      await tester.runAsync(() => container.read(authControllerProvider.future));
      expect((container.read(authControllerProvider).value! as SignedIn).me.membershipCount, 1);

      // Then the membership is revoked: no institution left, the home is a 404.
      backend.institutions.clear();
      backend.forcedProblems['GET /api/v1/institutions/i1/home'] = (status: 404, detail: 'Not found');
      final router = await _start(tester, container, '/');
      await _settle(tester);
      expect(container.read(currentInstitutionProvider), isNull);
      expect(_loc(router), '/', reason: 'not the institutions list');
      expect(find.byType(ParentHomeView), findsOneWidget);
      expect((container.read(authControllerProvider).value! as SignedIn).me.membershipCount, 0);
    });
  });

  testWidgets('a different user signing in after a sign-out from More lands on the home tab', (tester) async {
    final backend = staffBackend(roles: ['ADMIN'], home: homeJson(admin: adminSectionJson()));
    final container = await _container(refreshToken: 'r1', backend: backend, prefs: _chosenI1);
    final router = await _start(tester, container, '/more');
    await _settle(tester);
    expect(_loc(router), '/more');

    await tester.runAsync(() => container.read(authControllerProvider.notifier).logout());
    await tester.pumpAndSettle();
    expect(_loc(router), '/login');

    // A parent signs in on the same device.
    backend
      ..me = {...FakeBackend.meJson, 'id': 'u2', 'childrenCount': 1, 'membershipCount': 0}
      ..institutions.clear()
      ..children = [childJson('s1', 'يوسف', 'بن علي')];
    await tester.runAsync(() => container.read(authControllerProvider.notifier).login('p@b.c', 'x'));
    await _settle(tester);
    expect(_loc(router), '/');
    expect(find.byType(ParentHomeView), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 0);
  });

  testWidgets('after a sign-out, a later link still goes through login and back', (tester) async {
    final container = await _container(refreshToken: 'r1');
    final router = await _start(tester, container, '/institutions');
    await tester.runAsync(() => container.read(authControllerProvider.notifier).logout());
    await tester.pumpAndSettle();
    expect(_loc(router), '/login', reason: 'the sign-out itself drops from');

    // A warm-start App Link while signed out.
    router.go('/verify-email?token=t');
    await tester.pumpAndSettle();
    expect(_loc(router), '/login?from=${Uri.encodeComponent('/verify-email?token=t')}');

    await tester.runAsync(() => container.read(authControllerProvider.notifier).login('a@b.c', 'x'));
    await _settle(tester);
    expect(_loc(router), '/verify-email?token=t');
  });
}
