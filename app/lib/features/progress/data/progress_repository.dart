import 'package:api_client/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';

part 'progress_repository.g.dart';

@riverpod
Future<ProgressResponse> studentProgress(
  Ref ref,
  String iid,
  String sid,
) async {
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getProgressApi()
      .getStudentProgress(iid: iid, sid: sid);
  return res.data!;
}

/// Entries and attendance (the API returns up to 500 items).
@riverpod
Future<HistoryResponse> studentHistory(Ref ref, String iid, String sid) async {
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getProgressApi()
      .getStudentHistory(iid: iid, sid: sid);
  return res.data!;
}

@riverpod
Future<List<OverviewEntry>> classOverview(
  Ref ref,
  String iid,
  String cid,
) async {
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getClassesApi()
      .getClassOverview(iid: iid, cid: cid);
  return res.data!.toList();
}

/// Rating levels, for chip colours. Failing to load them only loses the colours.
@riverpod
Future<List<RatingLevelResponse>> progressRatingLevels(
  Ref ref,
  String iid,
) async {
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getRatingScaleApi()
      .listRatingLevels(iid: iid);
  return res.data!.toList();
}
