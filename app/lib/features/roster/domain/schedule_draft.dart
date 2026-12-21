import 'package:api_client/api_client.dart';

import '../../../core/ui/format_slot.dart' show prayersInOrder;

/// The most slots a class may have, as on the server.
const maxSlots = 14;

/// ISO weekdays (1 = Monday … 7 = Sunday) in the order they are shown.
const weekdaysFromSunday = [7, 1, 2, 3, 4, 5, 6];

/// The place of an ISO [weekday] in a week that starts on Sunday.
int dayRank(int weekday) => weekday % 7;

/// [slots] from Sunday to Saturday, keeping the server's order inside a day.
List<ScheduledSlotDto> fromSunday(Iterable<ScheduledSlotDto> slots) => [
  for (final day in weekdaysFromSunday) ...slots.where((s) => s.weekday == day),
];

SlotDto makeSlot(int weekday, PointDto start, PointDto? end) => SlotDto(
  (b) => b
    ..weekday = weekday
    ..start.replace(start)
    ..end = end?.toBuilder(),
);

/// Why the server would refuse a slot.
enum SlotProblem { order, duplicate }

/// The problem of each slot, null when it is fine: the server's own rules.
List<SlotProblem?> slotProblems(List<SlotDto> slots) {
  final seen = <SlotDto>{};
  return [
    for (final s in slots)
      if (!_goesForward(s.start, s.end))
        SlotProblem.order
      else if (!seen.add(s))
        SlotProblem.duplicate
      else
        null,
  ];
}

/// Two clock times or two prayers must go strictly forward. A mix is not
/// compared: the prayer's hour changes through the year.
bool _goesForward(PointDto start, PointDto? end) {
  if (end == null) return true;
  if (start.time != null && end.time != null) return start.time!.compareTo(end.time!) < 0;
  if (start.prayer != null && end.prayer != null) {
    return prayersInOrder.indexOf(start.prayer!) < prayersInOrder.indexOf(end.prayer!);
  }
  return true;
}

/// The slot «إضافة موعد» starts from: Sunday after Maghrib to Isha, or the
/// same on the next day without any slot. When every day is taken, the first
/// of a few usual slots not in [slots] yet, so that it is never a duplicate.
SlotDto newSlot(List<SlotDto> slots) {
  PointDto prayer(PointDtoPrayerEnum p) => PointDto((b) => b.prayer = p);
  SlotDto evening(int day) => makeSlot(day, prayer(PointDtoPrayerEnum.MAGHRIB), prayer(PointDtoPrayerEnum.ISHA));
  final sunday = evening(DateTime.sunday);
  if (!slots.contains(sunday)) return sunday;
  for (final day in weekdaysFromSunday) {
    if (!slots.any((s) => s.weekday == day)) return evening(day);
  }
  // Two per day make 14: with fewer slots than the maximum one is left.
  return [
    for (final day in weekdaysFromSunday) evening(day),
    for (final day in weekdaysFromSunday)
      makeSlot(day, prayer(PointDtoPrayerEnum.ASR), prayer(PointDtoPrayerEnum.MAGHRIB)),
  ].firstWhere((s) => !slots.contains(s), orElse: () => sunday);
}
