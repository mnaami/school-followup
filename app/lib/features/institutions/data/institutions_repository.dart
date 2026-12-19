import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';

part 'institutions_repository.g.dart';

/// The institutions the signed-in user belongs to, with their roles.
@riverpod
Future<List<InstitutionSummary>> institutions(Ref ref) async {
  // A different user must never see the previous user's list.
  ref.watch(authControllerProvider);
  final res = await ref.watch(apiClientProvider).getInstitutionsApi().listInstitutions();
  return res.data!.toList();
}

/// The user's roles in institution [iid] (empty when not a member).
@riverpod
Future<Set<Role>> rolesFor(Ref ref, String iid) async {
  final list = await ref.watch(institutionsProvider.future);
  for (final i in list) {
    if (i.id == iid) return i.roles.toSet();
  }
  return const {};
}

/// Roles in the institution currently chosen (empty while none is chosen).
final currentRolesProvider = Provider<AsyncValue<Set<Role>>>((ref) {
  final iid = ref.watch(currentInstitutionProvider);
  if (iid == null) return const AsyncData(<Role>{});
  return ref.watch(rolesForProvider(iid));
});

@riverpod
Future<InstitutionResponse> institutionDetail(Ref ref, String iid) async {
  final res = await ref.watch(apiClientProvider).getInstitutionsApi().getInstitution(iid: iid);
  return res.data!;
}

@riverpod
Future<List<MemberResponse>> members(Ref ref, String iid) async {
  final res = await ref.watch(apiClientProvider).getMembersApi().listMembers(iid: iid);
  return res.data!.toList();
}

@riverpod
Future<List<InvitationResponse>> invitations(Ref ref, String iid) async {
  final res = await ref.watch(apiClientProvider).getInvitationsApi().listInvitations(iid: iid);
  return res.data!.toList();
}

/// Writes to the institutions, members and invitations endpoints; refreshes
/// the cached reads they affect.
class InstitutionsRepository {
  InstitutionsRepository(this._ref);

  final Ref _ref;

  Future<InstitutionResponse> create(InstitutionRequest request) async {
    final res = await _ref.read(apiClientProvider).getInstitutionsApi().createInstitution(institutionRequest: request);
    _ref.invalidate(institutionsProvider);
    return res.data!;
  }

  Future<void> update(String iid, InstitutionRequest request) async {
    await _ref
        .read(apiClientProvider)
        .getInstitutionsApi()
        .updateInstitution(iid: iid, institutionRequest: request);
    _ref.invalidate(institutionDetailProvider(iid));
    _ref.invalidate(institutionsProvider);
  }

  Future<void> updateMember(String iid, String membershipId, MemberUpdateRequest request) async {
    await _ref
        .read(apiClientProvider)
        .getMembersApi()
        .updateMember(iid: iid, membershipId: membershipId, memberUpdateRequest: request);
    _ref.invalidate(membersProvider(iid));
    // The user may have just changed their own roles.
    _ref.invalidate(institutionsProvider);
  }

  Future<void> invite(String iid, InviteRequest request) async {
    await _ref.read(apiClientProvider).getInvitationsApi().createInvitation(iid: iid, inviteRequest: request);
    _ref.invalidate(invitationsProvider(iid));
  }

  Future<void> revoke(String iid, String invitationId) async {
    await _ref.read(apiClientProvider).getInvitationsApi().revokeInvitation(iid: iid, id: invitationId);
    _ref.invalidate(invitationsProvider(iid));
  }
}

final institutionsRepositoryProvider = Provider<InstitutionsRepository>((ref) => InstitutionsRepository(ref));
