import 'package:api_client/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/home/domain/home_kind.dart';

void main() {
  test('teacherRoleGivesTeacherHome', () {
    expect(homeKindFor(roles: {Role.TEACHER}, hasInstitution: true), HomeKind.teacher);
  });

  test('adminTeacherGivesTeacherHome', () {
    expect(homeKindFor(roles: {Role.ADMIN, Role.TEACHER}, hasInstitution: true), HomeKind.teacher);
  });

  test('adminOnlyGivesAdminHome', () {
    expect(homeKindFor(roles: {Role.ADMIN}, hasInstitution: true), HomeKind.admin);
  });

  test('noInstitutionGivesParentHome', () {
    expect(homeKindFor(roles: {}, hasInstitution: false), HomeKind.parent);
    // Roles without a chosen institution never give a staff home.
    expect(homeKindFor(roles: {Role.TEACHER}, hasInstitution: false), HomeKind.parent);
  });
}
