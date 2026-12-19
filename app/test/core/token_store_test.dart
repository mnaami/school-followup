import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/auth/token_store_io.dart';

class _FakeStorage implements FlutterSecureStorage {
  _FakeStorage({this.readThrows = false, this.deleteError});

  final bool readThrows;
  final PlatformException? deleteError;
  int deletes = 0;

  @override
  Future<String?> read({required String key, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async {
    if (readThrows) throw PlatformException(code: 'boom');
    return 'tok';
  }

  @override
  Future<void> delete({required String key, dynamic iOptions, dynamic aOptions, dynamic lOptions, dynamic webOptions, dynamic mOptions, dynamic wOptions}) async {
    deletes++;
    if (deleteError != null) throw deleteError!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('clear still deletes when the keychain read throws', () async {
    final storage = _FakeStorage(readThrows: true);
    await SecureTokenStore(storage).clear();
    expect(storage.deletes, 1);
  });

  test('clear swallows -34018 from delete', () async {
    final storage = _FakeStorage(deleteError: PlatformException(code: 'Unexpected security result code', message: '-34018'));
    await SecureTokenStore(storage).clear();
    expect(storage.deletes, 1);
  });

  test('clear rethrows other delete errors', () async {
    final storage = _FakeStorage(deleteError: PlatformException(code: 'other', message: 'disk'));
    await expectLater(SecureTokenStore(storage).clear(), throwsA(isA<PlatformException>()));
  });
}
