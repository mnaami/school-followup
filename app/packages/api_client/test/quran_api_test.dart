import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for QuranApi
void main() {
  final instance = ApiClient().getQuranApi();

  group(QuranApi, () {
    // Quran structure (surahs and division starts) for a riwaya
    //
    //Future<QuranStructureDto> getQuranStructure(String riwaya) async
    test('test getQuranStructure', () async {
      // TODO
    });

  });
}
