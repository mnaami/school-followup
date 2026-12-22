import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/accept_invitation_page.dart';
import '../features/auth/presentation/forgot_password_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/offline_page.dart';
import '../features/auth/presentation/register_page.dart';
import '../features/auth/presentation/reset_password_page.dart';
import '../features/auth/presentation/verify_email_page.dart';
import '../features/children/presentation/child_page.dart';
import '../features/children/presentation/children_page.dart';
import '../features/home/presentation/follow_up_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/institutions/presentation/create_institution_page.dart';
import '../features/institutions/presentation/institutions_page.dart';
import '../features/institutions/presentation/members_page.dart';
import '../features/institutions/presentation/settings_page.dart';
import '../features/more/presentation/more_page.dart';
import '../features/notifications/presentation/notifications_page.dart';
import '../features/parents/presentation/student_parents_page.dart';
import '../features/progress/presentation/class_overview_page.dart';
import '../features/progress/presentation/student_progress_page.dart';
import '../features/recording/presentation/record_session_page.dart';
import '../features/roster/presentation/class_page.dart';
import '../features/roster/presentation/classes_page.dart';
import '../features/roster/presentation/student_form_page.dart';
import 'auth/auth_controller.dart';
import 'shell/app_shell.dart';

const _publicPaths = {'/login', '/register', '/forgot', '/reset-password'};

bool _isPublic(String path) => _publicPaths.contains(path) || path.startsWith('/invitations/');

/// Only same-app absolute paths: blocks `https://…` and `//host` redirects.
bool _isSafeFrom(String? from) => from != null && from != '/' && from.startsWith('/') && !from.startsWith('//');

/// Re-runs the router's redirects when auth or the chosen institution change.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (prev, next) {
      // A session just ended (logout or expiry): the next sign-in may be
      // another user, so the location it ended on is not carried over to the
      // login page. Other (later) links keep `from`.
      if (prev?.value is SignedIn && next.value is SignedOut) {
        sessionJustEnded = true;
        endedAt = null;
      }
      if (next.value is SignedIn) {
        sessionJustEnded = false;
        endedAt = null;
      }
      notifyListeners();
    });
    ref.listen(currentInstitutionProvider, (_, _) => notifyListeners());
  }

  /// Set by the sign-out; the first protected redirect after it records
  /// [endedAt], the location the session ended on.
  bool sessionJustEnded = false;

  /// Redirects to this location go to a bare `/login` (the sign-out can
  /// re-run the redirect more than once, e.g. when the institution clears).
  String? endedAt;
}

String? _redirect(Ref ref, _RouterRefresh refresh, GoRouterState state) {
  final auth = ref.read(authControllerProvider);
  final uri = state.uri;
  final path = uri.path;
  final from = uri.queryParameters['from'];

  // Restoring the session: park on the splash, remembering where we were.
  if (auth.isLoading) {
    if (path == '/' || path == '/offline') return null;
    return '/?from=${Uri.encodeComponent(uri.toString())}';
  }

  // The session could not be restored (offline, server down): a retry page,
  // never the login form.
  if (auth.value is Offline) {
    if (path == '/offline') return null;
    final target = uri.toString();
    return '/offline?from=${Uri.encodeComponent(target)}';
  }

  if (auth.value is! SignedIn) {
    if (_isPublic(path)) {
      // The session ended on a public screen: nothing to drop later.
      refresh.sessionJustEnded = false;
      return null;
    }
    // After a logout or an expiry the next user may be someone else: they
    // start on the home, not on the previous user's tab or screen.
    if (refresh.sessionJustEnded) {
      refresh
        ..sessionJustEnded = false
        ..endedAt = uri.toString();
    }
    if (uri.toString() == refresh.endedAt) return '/login';
    // A cold-start link (e.g. an App Link) parked on the splash while the
    // session was restored: go back to it when it is a public screen.
    if (path == '/' && _isSafeFrom(from) && _isPublic(Uri.parse(from!).path)) return from;
    final target = path == '/' ? from : uri.toString();
    return _isSafeFrom(target)
        ? '/login?from=${Uri.encodeComponent(target!)}'
        : '/login';
  }

  final me = (auth.value! as SignedIn).me;
  if (path == '/') {
    if (_isSafeFrom(from)) return from;
    final iid = ref.read(currentInstitutionProvider);
    if (iid != null) return null; // staff home
    if (me.membershipCount > 0) return '/institutions'; // picker, then home
    if (me.childrenCount > 0) return null; // pure parent: parent home
    return '/institutions'; // nothing yet: create or join
  }
  if (path == '/login' || path == '/register' || path == '/forgot' || path == '/offline') {
    // An offline cold start (from=/) lands on `/` too: it is the home now.
    if (_isSafeFrom(from)) return from;
    return '/';
  }
  return null;
}

/// go_router needs a concrete start for a parameterized branch. It is never
/// used: the tabs always `go` to the chosen institution's location.
String _unusedBranchStart(String tab) => '/i/-/$tab';

/// The app's router. The tabs live in one [StatefulShellRoute] with the
/// bottom bar; every other route is top-level, so detail screens hide the bar
/// (they are pushed from the tabs, so back returns to the tab).
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, refresh, state),
    routes: [
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            ShellBranchStack(currentIndex: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/', builder: (context, state) => const HomePage())]),
          StatefulShellBranch(
            initialLocation: _unusedBranchStart('classes'),
            routes: [
              GoRoute(
                path: '/i/:iid/classes',
                builder: (context, state) => ClassesPage(iid: state.pathParameters['iid']!),
              ),
            ],
          ),
          StatefulShellBranch(
            initialLocation: _unusedBranchStart('members'),
            routes: [
              GoRoute(
                path: '/i/:iid/members',
                builder: (context, state) => MembersPage(iid: state.pathParameters['iid']!),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/notifications', builder: (context, state) => const NotificationsPage())],
          ),
          StatefulShellBranch(routes: [GoRoute(path: '/more', builder: (context, state) => const MorePage())]),
        ],
      ),
      GoRoute(path: '/offline', builder: (context, state) => const OfflinePage()),
      GoRoute(path: '/login', builder: (context, state) => LoginPage(from: state.uri.queryParameters['from'])),
      GoRoute(path: '/register', builder: (context, state) => RegisterPage(from: state.uri.queryParameters['from'])),
      GoRoute(path: '/forgot', builder: (context, state) => const ForgotPasswordPage()),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => ResetPasswordPage(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => VerifyEmailPage(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: '/invitations/:token',
        builder: (context, state) => AcceptInvitationPage(token: state.pathParameters['token']!),
      ),
      GoRoute(
        path: '/children',
        builder: (context, state) => const ChildrenPage(),
        // Nested, so a child opened with `go` (e.g. from a notification) still
        // has the children list under it for the back button.
        routes: [
          GoRoute(path: ':sid', builder: (context, state) => ChildPage(sid: state.pathParameters['sid']!)),
        ],
      ),
      GoRoute(path: '/institutions', builder: (context, state) => const InstitutionsPage()),
      GoRoute(path: '/institutions/new', builder: (context, state) => const CreateInstitutionPage()),
      GoRoute(
        path: '/i/:iid/classes/:cid',
        builder: (context, state) => ClassPage(iid: state.pathParameters['iid']!, cid: state.pathParameters['cid']!),
      ),
      GoRoute(
        path: '/i/:iid/classes/:cid/students/new',
        builder: (context, state) =>
            StudentFormPage(iid: state.pathParameters['iid']!, cid: state.pathParameters['cid']!),
      ),
      GoRoute(
        path: '/i/:iid/students/:sid/edit',
        builder: (context, state) =>
            StudentFormPage(iid: state.pathParameters['iid']!, sid: state.pathParameters['sid']!),
      ),
      GoRoute(
        path: '/i/:iid/classes/:cid/record',
        builder: (context, state) =>
            RecordSessionPage(iid: state.pathParameters['iid']!, cid: state.pathParameters['cid']!),
      ),
      GoRoute(
        path: '/i/:iid/classes/:cid/overview',
        builder: (context, state) =>
            ClassOverviewPage(iid: state.pathParameters['iid']!, cid: state.pathParameters['cid']!),
      ),
      GoRoute(
        path: '/i/:iid/students/:sid',
        builder: (context, state) =>
            StudentProgressPage(iid: state.pathParameters['iid']!, sid: state.pathParameters['sid']!),
      ),
      GoRoute(
        path: '/i/:iid/students/:sid/parents',
        builder: (context, state) =>
            StudentParentsPage(iid: state.pathParameters['iid']!, sid: state.pathParameters['sid']!),
      ),
      GoRoute(path: '/i/:iid/follow-up', builder: (context, state) => FollowUpPage(iid: state.pathParameters['iid']!)),
      GoRoute(
        path: '/i/:iid/settings',
        builder: (context, state) => SettingsPage(
          iid: state.pathParameters['iid']!,
          prayer: state.uri.queryParameters['section'] == 'prayer',
        ),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
