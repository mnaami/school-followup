import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for ClassesApi
void main() {
  final instance = ApiClient().getClassesApi();

  group(ClassesApi, () {
    //Future archiveClass(String iid, String cid) async
    test('test archiveClass', () async {
      // TODO
    });

    //Future<ClassResponse> createClass(String iid, ClassRequest classRequest) async
    test('test createClass', () async {
      // TODO
    });

    //Future<ClassResponse> getClass(String iid, String cid) async
    test('test getClass', () async {
      // TODO
    });

    //Future<BuiltList<OverviewEntry>> getClassOverview(String iid, String cid) async
    test('test getClassOverview', () async {
      // TODO
    });

    //Future<TemplateResponse> getSessionTemplate(String iid, String cid, String subject, { String date }) async
    test('test getSessionTemplate', () async {
      // TODO
    });

    //Future<BuiltList<ClassResponse>> listClasses(String iid, { bool archived }) async
    test('test listClasses', () async {
      // TODO
    });

    //Future<ClassResponse> setClassTeachers(String iid, String cid, TeachersRequest teachersRequest) async
    test('test setClassTeachers', () async {
      // TODO
    });

    //Future<ClassResponse> updateClass(String iid, String cid, ClassRequest classRequest) async
    test('test updateClass', () async {
      // TODO
    });

  });
}
