import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';
import '../../children/data/children_repository.dart' show NotSignedIn;

part 'home_repository.g.dart';

/// The signed-in user's id, watched so the homes are refetched — and never
/// show the previous user's data — when the user changes on a shared device.
String? _watchUserId(Ref ref) => ref.watch(
  authControllerProvider.select((s) {
    final v = s.value;
    return v is SignedIn ? v.me.id : null;
  }),
);

/// The teacher and admin home of institution [iid], with the unread count.
@riverpod
Future<HomeResponse> staffHome(Ref ref, String iid) async {
  if (_watchUserId(ref) == null) throw const NotSignedIn();
  final res = await ref.watch(apiClientProvider).getHomeApi().getInstitutionHome(iid: iid);
  return res.data!;
}

/// The parent home: one card per linked child, the latest notifications and
/// the unread count.
@riverpod
Future<ParentHomeResponse> parentHome(Ref ref) async {
  if (_watchUserId(ref) == null) throw const NotSignedIn();
  final res = await ref.watch(apiClientProvider).getHomeApi().getMyHome();
  return res.data!;
}
