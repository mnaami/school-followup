import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for SubjectsApi
void main() {
  final instance = ApiClient().getSubjectsApi();

  group(SubjectsApi, () {
    //Future archiveSubject(String iid, String id) async
    test('test archiveSubject', () async {
      // TODO
    });

    //Future<SubjectResponse> createSubject(String iid, SubjectCreateRequest subjectCreateRequest) async
    test('test createSubject', () async {
      // TODO
    });

    //Future<BuiltList<SubjectResponse>> listSubjects(String iid) async
    test('test listSubjects', () async {
      // TODO
    });

    //Future<SubjectResponse> updateSubject(String iid, String id, SubjectUpdateRequest subjectUpdateRequest) async
    test('test updateSubject', () async {
      // TODO
    });

  });
}
