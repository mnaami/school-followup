import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for StudentsApi
void main() {
  final instance = ApiClient().getStudentsApi();

  group(StudentsApi, () {
    //Future<StudentResponse> createStudent(String iid, StudentRequest studentRequest) async
    test('test createStudent', () async {
      // TODO
    });

    //Future deactivateStudent(String iid, String sid) async
    test('test deactivateStudent', () async {
      // TODO
    });

    //Future<StudentResponse> getStudent(String iid, String sid) async
    test('test getStudent', () async {
      // TODO
    });

    //Future<BuiltList<EnrollmentResponse>> listStudentEnrollments(String iid, String sid) async
    test('test listStudentEnrollments', () async {
      // TODO
    });

    //Future<BuiltList<StudentResponse>> listStudents(String iid, { String classId, bool active }) async
    test('test listStudents', () async {
      // TODO
    });

    //Future<StudentResponse> moveStudentClass(String iid, String sid, MoveRequest moveRequest) async
    test('test moveStudentClass', () async {
      // TODO
    });

    //Future<BaselineResponse> replaceBaseline(String iid, String sid, BaselineRequest baselineRequest) async
    test('test replaceBaseline', () async {
      // TODO
    });

    //Future<StudentResponse> updateStudent(String iid, String sid, StudentRequest studentRequest) async
    test('test updateStudent', () async {
      // TODO
    });

  });
}
