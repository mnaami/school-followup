import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for SessionsApi
void main() {
  final instance = ApiClient().getSessionsApi();

  group(SessionsApi, () {
    //Future deleteSession(String iid, String id) async
    test('test deleteSession', () async {
      // TODO
    });

    //Future<SessionResponse> getSession(String iid, String id) async
    test('test getSession', () async {
      // TODO
    });

    //Future<BuiltList<SessionSummaryResponse>> listSessions(String iid, { String classId, String from, String to }) async
    test('test listSessions', () async {
      // TODO
    });

    //Future<SessionResponse> putSession(String iid, String id, SessionCommand sessionCommand) async
    test('test putSession', () async {
      // TODO
    });

  });
}
