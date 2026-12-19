import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for InvitationsApi
void main() {
  final instance = ApiClient().getInvitationsApi();

  group(InvitationsApi, () {
    //Future<AcceptResponse> acceptInvitation(String token) async
    test('test acceptInvitation', () async {
      // TODO
    });

    //Future<InvitationResponse> createInvitation(String iid, InviteRequest inviteRequest) async
    test('test createInvitation', () async {
      // TODO
    });

    //Future<BuiltList<InvitationResponse>> listInvitations(String iid) async
    test('test listInvitations', () async {
      // TODO
    });

    //Future<InvitationPreview> previewInvitation(String token) async
    test('test previewInvitation', () async {
      // TODO
    });

    //Future revokeInvitation(String iid, String id) async
    test('test revokeInvitation', () async {
      // TODO
    });

  });
}
