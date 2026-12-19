import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';

import 'local_db_io.dart' if (dart.library.js_interop) 'local_db_web.dart';

/// The app's one local database. Stores: `quran` (structure cache), and the
/// outbox (Task 9). File-backed on Android/macOS, IndexedDB on Web. Tests
/// override this with `databaseFactoryMemory`.
const localDbName = 'school_followup.db';

final localDbProvider = Provider<Future<Database>>((ref) {
  final db = openPlatformDb(localDbName);
  // An open that failed has nothing to close (and must not surface again here).
  ref.onDispose(() => db.then((d) => d.close(), onError: (_) {}));
  return db;
});
