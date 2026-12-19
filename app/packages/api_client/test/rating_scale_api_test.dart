import 'package:test/test.dart';
import 'package:api_client/api_client.dart';


/// tests for RatingScaleApi
void main() {
  final instance = ApiClient().getRatingScaleApi();

  group(RatingScaleApi, () {
    //Future archiveRatingLevel(String iid, String id) async
    test('test archiveRatingLevel', () async {
      // TODO
    });

    //Future<RatingLevelResponse> createRatingLevel(String iid, RatingLevelRequest ratingLevelRequest) async
    test('test createRatingLevel', () async {
      // TODO
    });

    //Future<BuiltList<RatingLevelResponse>> listRatingLevels(String iid, { bool archived }) async
    test('test listRatingLevels', () async {
      // TODO
    });

    //Future<RatingLevelResponse> updateRatingLevel(String iid, String id, RatingLevelRequest ratingLevelRequest) async
    test('test updateRatingLevel', () async {
      // TODO
    });

  });
}
