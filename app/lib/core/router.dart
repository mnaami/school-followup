import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import '../features/auth/presentation/accept_invitation_page.dart';
import '../features/auth/presentation/forgot_password_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/offline_page.dart';
import '../features/auth/presentation/register_page.dart';
import '../features/auth/presentation/reset_password_page.dart';
import '../features/auth/presentation/verify_email_page.dart';
import '../features/children/presentation/child_page.dart';
import '../features/children/presentation/children_page.dart';
import '../features/institutions/presentation/create_institution_page.dart';
import '../features/institutions/presentation/institutions_page.dart';
import '../features/institutions/presentation/members_page.dart';
import '../features/institutions/presentation/settings_page.dart';
import '../features/notifications/presentation/notifications_page.dart';
import '../features/parents/presentation/student_parents_page.dart';
import '../features/progress/presentation/class_overview_page.dart';
import '../features/progress/presentation/student_progress_page.dart';
import '../features/recording/presentation/record_session_page.dart';
import '../features/roster/presentation/class_page.dart';
import '../features/roster/presentation/classes_page.dart';
import '../features/roster/presentation/student_form_page.dart';
import 'auth/auth_controller.dart';

const _publicPaths = {'/login', '/register', '/forgot', '/reset-password'};

bool _isPublic(String path) => _publicPaths.contains(path) || path.startsWith('/invitations/');

/// Only same-app absolute paths: blocks `https://…` and `//host` redirects.
bool _isSafeFrom(String? from) => from != null && from != '/' && from.startsWith('/') && !from.startsWith('//');

/// Re-runs the router's redirects when auth or the chosen institution change.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authControllerProvider, (_, _) => notifyListeners());
    ref.listen(currentInstitutionProvider, (_, _) => notifyListeners());
  }
}

String? _redirect(Ref ref, GoRouterState state) {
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
    if (_isPublic(path)) return null;
    // A cold-start link (e.g. an App Link) parked on the splash while the
    // session was restored: go back to it when it is a public screen.
    if (path == '/' && _isSafeFrom(from) && _isPublic(Uri.parse(from!).path)) return from;
    final target = path == '/' ? from : uri.toString();
    return _isSafeFrom(target)
        ? '/login?from=${Uri.encodeComponent(target!)}'
        : '/login';
  }

  final me = (auth.value! as SignedIn).me;
  // With no institution chosen, a parent starts on their children.
  final noInstitutionHome = me.childrenCount > 0 ? '/children' : '/institutions';
  if (path == '/') {
    if (_isSafeFrom(from)) return from;
    final iid = ref.read(currentInstitutionProvider);
    return iid == null ? noInstitutionHome : '/i/$iid/classes';
  }
  if (path == '/login' || path == '/register' || path == '/forgot' || path == '/offline') {
    if (_isSafeFrom(from)) return from;
    // An offline cold start remembers `/` as where it was: resume the stored
    // institution like the splash does, instead of the institutions list.
    final iid = ref.read(currentInstitutionProvider);
    if (path == '/offline' && from == '/') return iid == null ? noInstitutionHome : '/i/$iid/classes';
    return iid == null ? noInstitutionHome : '/institutions';
  }
  return null;
}

class _Placeholder extends StatelessWidget {
  const _Placeholder(this.title, {this.busy = false});

  final String title;
  final bool busy;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: busy ? const Center(child: CircularProgressIndicator()) : null,
      );
}

/// The app's router. Page bodies owned by later tasks are placeholders here.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => _Placeholder(AppLocalizations.of(context).appTitle, busy: true),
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
      GoRoute(path: '/notifications', builder: (context, state) => const NotificationsPage()),
      GoRoute(path: '/institutions', builder: (context, state) => const InstitutionsPage()),
      GoRoute(path: '/institutions/new', builder: (context, state) => const CreateInstitutionPage()),
      GoRoute(path: '/i/:iid/classes', builder: (context, state) => ClassesPage(iid: state.pathParameters['iid']!)),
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
      GoRoute(path: '/i/:iid/members', builder: (context, state) => MembersPage(iid: state.pathParameters['iid']!)),
      GoRoute(path: '/i/:iid/settings', builder: (context, state) => SettingsPage(iid: state.pathParameters['iid']!)),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
