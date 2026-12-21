import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/page_width.dart';
import '../../../core/ui/app_logo.dart';
import '../../../core/ui/states.dart';
import '../../institutions/data/institutions_repository.dart' show institutionsProvider;
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/home_repository.dart';
import '../domain/home_kind.dart';
import 'admin_home.dart';
import 'parent_home.dart';
import 'record_session_fab.dart';
import 'teacher_home.dart';

bool _isNotFound(Object? e) => e is DioException && e.response?.statusCode == 404;

/// The institution being forgotten, so rebuilds meanwhile do not start again.
String? _forgetting;

/// Forgets the stored institution [iid] after this frame (its membership was
/// revoked or disabled); the router then sends the user to the picker, or a
/// user with no membership left but children to the parent home. `/me` is
/// reloaded first: the router decides from its `membershipCount`.
void _forget(BuildContext context, WidgetRef ref, String iid) {
  if (_forgetting == iid) return;
  _forgetting = iid;
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      if (!context.mounted || ref.read(currentInstitutionProvider) != iid) return;
      ref.invalidate(institutionsProvider);
      await ref.read(authControllerProvider.notifier).refreshMe();
      if (!context.mounted || ref.read(currentInstitutionProvider) != iid) return;
      await ref.read(currentInstitutionProvider.notifier).clear();
    } finally {
      _forgetting = null;
    }
  });
}

/// `/`: the splash while the session restores, then the home of the user's
/// role in the chosen institution (the parent home without one).
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(authControllerProvider).value is! SignedIn) return const BrandSplash();
    final kind = ref.watch(homeKindProvider);
    final iid = ref.watch(currentInstitutionProvider);
    return kind.when(
      loading: () => const Scaffold(body: SkeletonList()),
      error: (e, _) => Scaffold(
        body: LoadError(error: e, onRetry: () => ref.invalidate(homeKindProvider)),
      ),
      data: (k) {
        // A stored institution with no roles in it is no longer a membership.
        if (k == HomeKind.parent && iid != null) _forget(context, ref, iid);
        if (k == HomeKind.parent || iid == null) {
          final home = ref.watch(parentHomeProvider);
          return Scaffold(
            body: PageWidth(child: SafeArea(
              bottom: false,
              child: home.when(
                loading: () => const SkeletonList(),
                error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(parentHomeProvider)),
                data: (d) => ParentHomeView(data: d),
              ),
            )),
          );
        }
        // Watched per institution: a switch shows the new one loading, never
        // the previous institution's data.
        final home = ref.watch(staffHomeProvider(iid));
        // The stored institution is gone (membership revoked or disabled).
        if (_isNotFound(home.error)) _forget(context, ref, iid);
        return Scaffold(
          body: PageWidth(child: SafeArea(
            bottom: false,
            child: home.when(
              loading: () => const SkeletonList(),
              error: (e, _) => _isNotFound(e)
                  ? const SkeletonList()
                  : LoadError(error: e, onRetry: () => ref.invalidate(staffHomeProvider(iid))),
              data: (h) => k == HomeKind.admin && h.admin != null
                  ? AdminHomeView(iid: iid, admin: h.admin!, institutionName: h.institutionName, today: h.today)
                  : TeacherHomeView(iid: iid, home: h),
            ),
          )),
          floatingActionButton: k == HomeKind.teacher
              ? RecordSessionFab(iid: iid, classes: home.value?.teacher?.classes.toList() ?? const [])
              : null,
        );
      },
    );
  }
}
