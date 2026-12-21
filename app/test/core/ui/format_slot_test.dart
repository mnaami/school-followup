import 'package:api_client/api_client.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/ui/format_slot.dart';
import 'package:school_followup/l10n/app_localizations.dart';

final _ar = lookupAppLocalizations(const Locale('ar'));
final _en = lookupAppLocalizations(const Locale('en'));

PointDto _p(PointDtoPrayerEnum prayer) => PointDto((b) => b.prayer = prayer);
PointDto _t(String time) => PointDto((b) => b.time = time);

final _fajr = _p(PointDtoPrayerEnum.FAJR);
final _maghrib = _p(PointDtoPrayerEnum.MAGHRIB);
final _isha = _p(PointDtoPrayerEnum.ISHA);

/// The text a reader sees: without the invisible direction isolates.
String _seen(String? s) => s!.replaceAll(RegExp('[\u2066\u2069]'), '');

void main() {
  test('Arabic lines', () {
    expect(slotLine(_maghrib, _isha, _ar), 'من بعد المغرب إلى العشاء');
    expect(_seen(slotLine(_t('18:00'), _t('19:00'), _ar)), 'من 18:00 إلى 19:00');
    expect(slotLine(_fajr, null, _ar), 'بعد الفجر');
    expect(_seen(slotLine(_t('18:00'), null, _ar)), '18:00');
  });

  test('a clock time and a prayer mixed', () {
    expect(_seen(slotLine(_maghrib, _t('19:30'), _ar)), 'من بعد المغرب إلى 19:30');
    expect(_seen(slotLine(_t('17:00'), _maghrib, _ar)), 'من 17:00 إلى المغرب');
    expect(_seen(slotLine(_t('17:00'), _maghrib, _en)), '17:00 to Maghrib');
  });

  test('English lines', () {
    expect(slotLine(_maghrib, _isha, _en), 'After Maghrib to Isha');
    expect(_seen(slotLine(_t('18:00'), _t('19:00'), _en)), '18:00 to 19:00');
    expect(slotLine(_fajr, null, _en), 'After Fajr');
  });

  test('every prayer has its name', () {
    expect([for (final p in prayersInOrder) prayerName(p, _ar)], ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء']);
    expect([for (final p in prayersInOrder) prayerName(p, _en)], ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']);
  });

  test('times are direction-isolated', () {
    expect(slotLine(_t('18:00'), _t('19:00'), _ar), 'من \u206618:00\u2069 إلى \u206619:00\u2069');
    expect(slotHours(_maghrib, '17:39', _isha, '19:03', _ar), '\u206617:39 – 19:03\u2069');
  });

  test('hours beside a slot with a calculated prayer', () {
    expect(_seen(slotHours(_maghrib, '17:39', _isha, '19:03', _ar)), '17:39 – 19:03');
    expect(_seen(slotHours(_fajr, '06:23', null, null, _ar)), '06:23');
    expect(_seen(slotHours(_maghrib, '17:39', _t('19:30'), '19:30', _ar)), '17:39 – 19:30');
    expect(_seen(slotHours(_t('17:00'), '17:00', _maghrib, '17:39', _ar)), '17:00 – 17:39');
  });

  test('no hours for clock times, nor for a prayer without a wilaya', () {
    expect(slotHours(_t('18:00'), '18:00', _t('19:00'), '19:00', _ar), isNull);
    expect(slotHours(_t('18:00'), '18:00', null, null, _ar), isNull);
    expect(slotHours(_maghrib, null, _isha, null, _ar), isNull);
    expect(slotHours(_maghrib, null, _t('19:30'), '19:30', _ar), isNull);
    expect(slotHours(_t('17:00'), '17:00', _maghrib, null, _ar), isNull);
  });

  test('an end that is not after the start shows the start hour only', () {
    // Over the year Maghrib moves past a fixed clock end, and the reverse.
    expect(_seen(slotHours(_maghrib, '19:03', _t('19:00'), '19:00', _ar)), '19:03');
    expect(_seen(slotHours(_maghrib, '19:00', _t('19:00'), '19:00', _ar)), '19:00');
    expect(_seen(slotHours(_t('18:00'), '18:00', _isha, '17:30', _ar)), '18:00');
    expect(_seen(slotHours(_maghrib, '17:39', _isha, '19:03', _ar)), '17:39 – 19:03');
  });

  test('summaries of a prayer with an hour to a clock time, and a clock time to a prayer', () {
    expect(_seen(slotSummary('الأحد', _maghrib, '17:39', _t('19:30'), _ar)), 'الأحد بعد المغرب (17:39) إلى 19:30');
    expect(_seen(slotSummary('Sunday', _maghrib, '17:39', _t('19:30'), _en)), 'Sunday after Maghrib (17:39) to 19:30');
    expect(_seen(slotSummary('الأحد', _t('17:00'), '17:00', _maghrib, _ar)), 'الأحد من 17:00 إلى المغرب');
    expect(_seen(slotSummary('Sunday', _t('17:00'), '17:00', _maghrib, _en)), 'Sunday 17:00 to Maghrib');
  });
}
