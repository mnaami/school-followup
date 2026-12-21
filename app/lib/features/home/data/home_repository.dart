import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/outbox/outbox_providers.dart';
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
  ref.watch(appLanguageProvider); // the labels come in the app's language
  if (_watchUserId(ref) == null) throw const NotSignedIn();
  // A session of this institution reached the server: «تمّ اليوم» and the
  // counts changed. (The home stays alive under the unread badge, so it would
  // otherwise never refetch.)
  final sent = ref.watch(syncEngineProvider).sent.where((id) => id == iid).listen((_) => ref.invalidateSelf());
  ref.onDispose(sent.cancel);
  final res = await ref.watch(apiClientProvider).getHomeApi().getInstitutionHome(iid: iid);
  return res.data!;
}

/// The parent home: one card per linked child, the latest notifications and
/// the unread count.
@riverpod
Future<ParentHomeResponse> parentHome(Ref ref) async {
  ref.watch(appLanguageProvider); // the labels come in the app's language
  if (_watchUserId(ref) == null) throw const NotSignedIn();
  final res = await ref.watch(apiClientProvider).getHomeApi().getMyHome();
  return res.data!;
}
