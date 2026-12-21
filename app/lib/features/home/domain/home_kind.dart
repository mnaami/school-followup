import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../institutions/data/institutions_repository.dart';

/// Which home the signed-in user sees.
enum HomeKind { teacher, admin, parent }

/// Teacher wins over admin (an admin who teaches gets the teacher home with
/// an admin card). Without a chosen institution it is the parent home.
HomeKind homeKindFor({required Set<Role> roles, required bool hasInstitution}) {
  if (hasInstitution && roles.contains(Role.TEACHER)) return HomeKind.teacher;
  if (hasInstitution && roles.contains(Role.ADMIN)) return HomeKind.admin;
  return HomeKind.parent;
}

final homeKindProvider = Provider<AsyncValue<HomeKind>>((ref) {
  final hasInstitution = ref.watch(currentInstitutionProvider) != null;
  return ref.watch(currentRolesProvider).whenData((roles) => homeKindFor(roles: roles, hasInstitution: hasInstitution));
});
