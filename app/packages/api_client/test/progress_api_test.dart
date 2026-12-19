import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for ProgressApi
void main() {
  final instance = ApiClient().getProgressApi();

  group(ProgressApi, () {
    //Future<HistoryResponse> getStudentHistory(String iid, String sid, { String from, String to }) async
    test('test getStudentHistory', () async {
      // TODO
    });

    //Future<ProgressResponse> getStudentProgress(String iid, String sid) async
    test('test getStudentProgress', () async {
      // TODO
    });

  });
}
