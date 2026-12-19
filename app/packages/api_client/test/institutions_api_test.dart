import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for InstitutionsApi
void main() {
  final instance = ApiClient().getInstitutionsApi();

  group(InstitutionsApi, () {
    //Future<InstitutionResponse> createInstitution(InstitutionRequest institutionRequest) async
    test('test createInstitution', () async {
      // TODO
    });

    //Future<InstitutionResponse> getInstitution(String iid) async
    test('test getInstitution', () async {
      // TODO
    });

    //Future<BuiltList<InstitutionSummary>> listInstitutions() async
    test('test listInstitutions', () async {
      // TODO
    });

    //Future<InstitutionResponse> updateInstitution(String iid, InstitutionRequest institutionRequest) async
    test('test updateInstitution', () async {
      // TODO
    });

  });
}
