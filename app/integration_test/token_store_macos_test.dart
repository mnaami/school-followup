import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:school_followup/core/auth/token_store_io.dart';

/// Run on a real desktop: `flutter test integration_test -d macos`.
/// Proves the secure token store round-trips through the platform keychain.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SecureTokenStore writes, reads and clears the refresh token', (tester) async {
    final store = SecureTokenStore();
    await store.clear();
    expect(await store.read(), isNull);

    await store.write('refresh-token-1');
    expect(await store.read(), 'refresh-token-1');

    await store.write('refresh-token-2');
    expect(await store.read(), 'refresh-token-2');

    await store.clear();
    expect(await store.read(), isNull);
  });
}
