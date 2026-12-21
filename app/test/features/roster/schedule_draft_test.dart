import 'package:api_client/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/features/roster/domain/schedule_draft.dart';

PointDto _p(PointDtoPrayerEnum p) => PointDto((b) => b.prayer = p);
PointDto _t(String t) => PointDto((b) => b.time = t);

final _asr = _p(PointDtoPrayerEnum.ASR);
final _maghrib = _p(PointDtoPrayerEnum.MAGHRIB);
final _isha = _p(PointDtoPrayerEnum.ISHA);

void main() {
  test('days run from Sunday to Saturday', () {
    final days = [1, 2, 3, 4, 5, 6, 7]..sort((a, b) => dayRank(a).compareTo(dayRank(b)));
    expect(days, [7, 1, 2, 3, 4, 5, 6]);
    expect(weekdaysFromSunday, days);
  });

  test('two clock times or two prayers must go forward', () {
    SlotProblem? of(PointDto a, PointDto? b) => slotProblems([makeSlot(7, a, b)]).single;
    expect(of(_t('18:00'), _t('19:00')), isNull);
    expect(of(_t('18:00'), _t('18:00')), SlotProblem.order);
    expect(of(_t('18:00'), _t('09:00')), SlotProblem.order);
    expect(of(_maghrib, _isha), isNull);
    expect(of(_maghrib, _maghrib), SlotProblem.order);
    expect(of(_isha, _asr), SlotProblem.order);
    expect(of(_maghrib, null), isNull);
    // A mix is not compared: the prayer's hour changes through the year.
    expect(of(_isha, _t('08:00')), isNull);
    expect(of(_t('23:00'), _asr), isNull);
  });

  test('the second of two equal slots is a duplicate', () {
    expect(
      slotProblems([
        makeSlot(7, _maghrib, _isha),
        makeSlot(1, _maghrib, _isha),
        makeSlot(7, _maghrib, null),
        makeSlot(7, _maghrib, _isha),
      ]),
      [null, null, null, SlotProblem.duplicate],
    );
  });

  test('a new slot is Sunday after Maghrib to Isha, else the next free day', () {
    final sunday = makeSlot(7, _maghrib, _isha);
    expect(newSlot([]), sunday);
    expect(newSlot([makeSlot(7, _t('18:00'), null)]), sunday, reason: 'another slot that day is fine');
    expect(newSlot([sunday]), makeSlot(1, _maghrib, _isha));
    expect(newSlot([sunday, makeSlot(1, _t('18:00'), null)]), makeSlot(2, _maghrib, _isha));
  });

  test('adding up to the maximum never makes a duplicate', () {
    final slots = <SlotDto>[];
    while (slots.length < maxSlots) {
      slots.add(newSlot(slots));
    }
    expect(slotProblems(slots), everyElement(isNull));
  });
}
