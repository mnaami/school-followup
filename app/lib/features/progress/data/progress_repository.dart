import 'package:api_client/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/time/institution_today.dart';
import '../../roster/data/roster_repository.dart' show isoDate;

part 'progress_repository.g.dart';

@riverpod
Future<ProgressResponse> studentProgress(
  Ref ref,
  String iid,
  String sid,
) async {
  ref.watch(appLanguageProvider); // the labels come in the app's language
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
  ref.watch(appLanguageProvider); // the labels come in the app's language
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
  ref.watch(appLanguageProvider); // the labels come in the app's language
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
  ref.watch(appLanguageProvider); // the labels come in the app's language
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getRatingScaleApi()
      .listRatingLevels(iid: iid);
  return res.data!.toList();
}

/// The class's sessions of the last 30 days (today included), newest first.
@riverpod
Future<List<SessionSummaryResponse>> classSessions(
  Ref ref,
  String iid,
  String cid,
) async {
  ref.watch(authControllerProvider);
  final today = await ref.watch(institutionTodayProvider(iid).future);
  final from = DateTime(today.year, today.month, today.day - 29);
  final res = await ref
      .watch(apiClientProvider)
      .getSessionsApi()
      .listSessions(
        iid: iid,
        classId: cid,
        from: isoDate(from),
        to: isoDate(today),
      );
  return res.data!.toList()..sort((a, b) => b.date.compareTo(a.date));
}

/// Subject names by id, archived ones included (old sessions keep theirs).
@riverpod
Future<Map<String, String>> subjectNames(Ref ref, String iid) async {
  ref.watch(appLanguageProvider); // the labels come in the app's language
  ref.watch(authControllerProvider);
  final res = await ref
      .watch(apiClientProvider)
      .getSubjectsApi()
      .listSubjects(iid: iid);
  return {for (final s in res.data!) s.id: s.name};
}
