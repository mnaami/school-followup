import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/ui/app_logo.dart';
import '../../../core/ui/states.dart';
import '../../institutions/presentation/admin_gate.dart' show LoadError;
import '../data/home_repository.dart';
import '../domain/home_kind.dart';
import 'admin_home.dart';
import 'parent_home.dart';
import 'record_session_fab.dart';
import 'teacher_home.dart';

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
        if (k == HomeKind.parent || iid == null) {
          final home = ref.watch(parentHomeProvider);
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: home.when(
                loading: () => const SkeletonList(),
                error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(parentHomeProvider)),
                data: (d) => ParentHomeView(data: d),
              ),
            ),
          );
        }
        // Watched per institution: a switch shows the new one loading, never
        // the previous institution's data.
        final home = ref.watch(staffHomeProvider(iid));
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: home.when(
              loading: () => const SkeletonList(),
              error: (e, _) => LoadError(error: e, onRetry: () => ref.invalidate(staffHomeProvider(iid))),
              data: (h) => k == HomeKind.admin && h.admin != null
                  ? AdminHomeView(iid: iid, admin: h.admin!, institutionName: h.institutionName, today: h.today)
                  : TeacherHomeView(iid: iid, home: h),
            ),
          ),
          floatingActionButton: k == HomeKind.teacher
              ? RecordSessionFab(iid: iid, classes: home.value?.teacher?.classes.toList() ?? const [])
              : null,
        );
      },
    );
  }
}
