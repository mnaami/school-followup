import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';

part 'parent_links_repository.g.dart';

/// Linked parents and pending invitations of one student.
@riverpod
Future<StudentParentsResponse> studentParents(Ref ref, String iid, String sid) async {
  // A different user must never see the previous user's data.
  ref.watch(authControllerProvider);
  final res = await ref.watch(apiClientProvider).getParentsApi().listStudentParents(iid: iid, sid: sid);
  return res.data!;
}

/// Writes to the parent-link endpoints; refreshes the list they affect.
class ParentLinksRepository {
  ParentLinksRepository(this._ref);

  final Ref _ref;

  ParentsApi get _api => _ref.read(apiClientProvider).getParentsApi();

  Future<AddParentResultStatusEnum> add(String iid, String sid, AddParentRequest request) async {
    final res = await _api.addStudentParent(iid: iid, sid: sid, addParentRequest: request);
    _ref.invalidate(studentParentsProvider(iid, sid));
    return res.data!.status;
  }

  Future<void> removeLinked(String iid, String sid, String parentUserId) async {
    await _api.removeStudentParent(iid: iid, sid: sid, parentUserId: parentUserId);
    _ref.invalidate(studentParentsProvider(iid, sid));
  }

  Future<void> cancelInvitation(String iid, String sid, String invitationId) async {
    await _api.removePendingParent(iid: iid, sid: sid, invitationId: invitationId);
    _ref.invalidate(studentParentsProvider(iid, sid));
  }
}

final parentLinksRepositoryProvider = Provider<ParentLinksRepository>((ref) => ParentLinksRepository(ref));
