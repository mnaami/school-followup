import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/l10n/app_language.dart';

part 'children_repository.g.dart';

/// The signed-in user's id, watched so that every provider below is rebuilt
/// — and never shows the previous user's data — when the user changes on a
/// shared device. A reload of the same user's `/me` does not refetch.
String? _watchUserId(Ref ref) => ref.watch(
  authControllerProvider.select((s) {
    final v = s.value;
    return v is SignedIn ? v.me.id : null;
  }),
);

/// Thrown instead of calling the API while nobody is signed in.
class NotSignedIn implements Exception {
  const NotSignedIn();
}

/// The children the signed-in user is linked to as a parent.
@riverpod
Future<List<ChildSummaryDto>> myChildren(Ref ref) async {
  ref.watch(appLanguageProvider); // the labels come in the app's language
  if (_watchUserId(ref) == null) return const [];
  final res = await ref.watch(apiClientProvider).getChildrenApi().listMyChildren();
  return res.data!.toList();
}

@riverpod
Future<ProgressResponse> childProgress(Ref ref, String sid) async {
  ref.watch(appLanguageProvider); // the labels come in the app's language
  if (_watchUserId(ref) == null) throw const NotSignedIn();
  final res = await ref.watch(apiClientProvider).getChildrenApi().getChildProgress(sid: sid);
  return res.data!;
}

/// The child's entries (no private notes: the parent DTO has none).
@riverpod
Future<List<ParentEntryDto>> childHistory(Ref ref, String sid) async {
  ref.watch(appLanguageProvider); // the labels come in the app's language
  if (_watchUserId(ref) == null) throw const NotSignedIn();
  final res = await ref.watch(apiClientProvider).getChildrenApi().getChildHistory(sid: sid);
  return res.data!.entries.toList();
}

@riverpod
Future<List<ParentAttendanceDto>> childAttendance(Ref ref, String sid) async {
  ref.watch(appLanguageProvider); // the labels come in the app's language
  if (_watchUserId(ref) == null) throw const NotSignedIn();
  final res = await ref.watch(apiClientProvider).getChildrenApi().getChildAttendance(sid: sid);
  return res.data!.toList();
}
