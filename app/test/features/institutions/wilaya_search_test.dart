import 'package:api_client/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/institutions/presentation/wilaya_picker.dart';

// Arabic as escapes: Arabic text lives in the ARBs only (arb_parity_test).
WilayaDto _w(String code, String ar, String latin) => WilayaDto(
  (b) => b
    ..code = code
    ..nameAr = ar
    ..nameLatin = latin,
);

final _msila = _w('28', '\u0627\u0644\u0645\u0633\u064A\u0644\u0629', "M'Sila");
final _mghair = _w('57', '\u0627\u0644\u0645\u063A\u064A\u0631', "El M'Ghair");
final _inSalah = _w('53', '\u0625\u0646 \u0635\u0627\u0644\u062D', 'In Salah');
final _tamanrasset = _w('11', '\u062A\u0645\u0646\u0631\u0627\u0633\u062A', 'Tamanrasset');
final _algiers = _w('16', '\u0627\u0644\u062C\u0632\u0627\u0626\u0631', 'Alger');

void main() {
  test('apostrophes of either kind are ignored in the query and the names', () {
    expect(wilayaMatches(_msila, 'msila'), isTrue);
    expect(wilayaMatches(_msila, 'M\u2019Sila'), isTrue);
    expect(wilayaMatches(_msila, "m'sila"), isTrue);
    expect(wilayaMatches(_mghair, 'el mghair'), isTrue);
    expect(wilayaMatches(_mghair, 'El M\u2019Ghair'), isTrue);
    expect(wilayaMatches(_mghair, 'msila'), isFalse);
  });

  test('the Arabic Ain Salah finds 53 and Tamanghasset finds 11, besides the listed names', () {
    expect(wilayaMatches(_inSalah, '\u0639\u064A\u0646 \u0635\u0627\u0644\u062D'), isTrue);
    expect(wilayaMatches(_inSalah, '\u0625\u0646 \u0635\u0627\u0644\u062D'), isTrue);
    expect(wilayaMatches(_tamanrasset, '\u062A\u0627\u0645\u0646\u063A\u0633\u062A'), isTrue);
    expect(wilayaMatches(_tamanrasset, '\u062A\u0645\u0646\u0631\u0627\u0633\u062A'), isTrue);
    expect(wilayaMatches(_tamanrasset, '\u0639\u064A\u0646 \u0635\u0627\u0644\u062D'), isFalse);
    expect(wilayaMatches(_inSalah, '\u062A\u0627\u0645\u0646\u063A\u0633\u062A'), isFalse);
  });

  test('the earlier matching still works', () {
    expect(wilayaMatches(_algiers, 'alger'), isTrue);
    expect(wilayaMatches(_algiers, '16'), isTrue);
    expect(wilayaMatches(_inSalah, 'IN SALAH'), isTrue);
  });
}
