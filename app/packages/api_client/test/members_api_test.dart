import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for MembersApi
void main() {
  final instance = ApiClient().getMembersApi();

  group(MembersApi, () {
    //Future<BuiltList<MemberResponse>> listMembers(String iid) async
    test('test listMembers', () async {
      // TODO
    });

    //Future<MemberResponse> updateMember(String iid, String membershipId, MemberUpdateRequest memberUpdateRequest) async
    test('test updateMember', () async {
      // TODO
    });

  });
}
