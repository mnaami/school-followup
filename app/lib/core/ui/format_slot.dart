import 'package:api_client/api_client.dart';

import '../../l10n/app_localizations.dart';
import 'format_date.dart';

/// The five prayers in the order of the day, as the server orders them.
const prayersInOrder = [
  PointDtoPrayerEnum.FAJR,
  PointDtoPrayerEnum.DHUHR,
  PointDtoPrayerEnum.ASR,
  PointDtoPrayerEnum.MAGHRIB,
  PointDtoPrayerEnum.ISHA,
];

String prayerName(PointDtoPrayerEnum prayer, AppLocalizations l) => switch (prayer) {
  PointDtoPrayerEnum.FAJR => l.prayerFajr,
  PointDtoPrayerEnum.DHUHR => l.prayerDhuhr,
  PointDtoPrayerEnum.ASR => l.prayerAsr,
  PointDtoPrayerEnum.MAGHRIB => l.prayerMaghrib,
  _ => l.prayerIsha,
};

/// [text] kept left to right inside Arabic text (Unicode LRI … PDI).
String isolateLtr(String text) => '\u2066$text\u2069';

/// «المغرب» or «18:00».
String pointName(PointDto p, AppLocalizations l) =>
    p.prayer != null ? prayerName(p.prayer!, l) : isolateLtr(p.time ?? '');

/// When a slot is: «من بعد المغرب إلى العشاء», «من 18:00 إلى 19:00»,
/// «بعد الفجر». Each combination is one whole sentence in the ARBs.
String slotLine(PointDto start, PointDto? end, AppLocalizations l) {
  final from = pointName(start, l);
  final afterPrayer = start.prayer != null;
  if (end == null) return afterPrayer ? l.slotPrayer(from) : l.slotClock(from);
  final to = pointName(end, l);
  return switch ((afterPrayer, end.prayer != null)) {
    (true, true) => l.slotPrayerToPrayer(from, to),
    (true, false) => l.slotPrayerToClock(from, to),
    (false, true) => l.slotClockToPrayer(from, to),
    (false, false) => l.slotClockToClock(from, to),
  };
}

/// The hours beside [slotLine]: «17:39 – 19:03», or «06:23» without an end
/// (or with one that is not after the start).
/// Null when they add nothing: clock times only, or a prayer whose hour is
/// unknown because the institution has no wilaya.
String? slotHours(PointDto start, String? startsAt, PointDto? end, String? endsAt, AppLocalizations l) {
  final calculated = (start.prayer != null && startsAt != null) || (end?.prayer != null && endsAt != null);
  if (!calculated || startsAt == null) return null;
  // Mixed prayer and clock slots drift over the year: an end that is not after the start (zero-padded
  // «HH:mm» compares as text) shows the start hour only.
  final showEnd = end != null && endsAt != null && endsAt.compareTo(startsAt) > 0;
  return isolateLtr(showEnd ? l.slotHoursRange(startsAt, endsAt) : startsAt);
}

/// Whether a prayer of the slot has no calculated hour: no wilaya is set.
bool slotMissesHours(PointDto start, String? startsAt, PointDto? end, String? endsAt) =>
    (start.prayer != null && startsAt == null) || (end?.prayer != null && endsAt == null);

/// One occurrence as a whole sentence: «اليوم بعد المغرب (17:39) إلى العشاء»,
/// «الثلاثاء 18:00». [day] is «اليوم» or a weekday name. The hour shows after
/// the prayer that starts the slot, never after the end, and only when the
/// server calculated it.
String slotSummary(String day, PointDto start, String? startsAt, PointDto? end, AppLocalizations l) {
  final from = pointName(start, l);
  final to = end == null ? '' : pointName(end, l);
  final endsInPrayer = end?.prayer != null;
  if (start.prayer != null && startsAt != null) {
    final hour = isolateLtr(startsAt);
    return end == null
        ? l.slotSummaryPrayerHour(day, from, hour)
        : endsInPrayer
        ? l.slotSummaryPrayerHourToPrayer(day, from, hour, to)
        : l.slotSummaryPrayerHourToClock(day, from, hour, to);
  }
  if (start.prayer != null) {
    return end == null
        ? l.slotSummaryPrayer(day, from)
        : endsInPrayer
        ? l.slotSummaryPrayerToPrayer(day, from, to)
        : l.slotSummaryPrayerToClock(day, from, to);
  }
  return end == null
      ? l.slotSummaryClock(day, from)
      : endsInPrayer
      ? l.slotSummaryClockToPrayer(day, from, to)
      : l.slotSummaryClockToClock(day, from, to);
}

/// [slotSummary] of a dated occurrence, with «اليوم» when it is [today],
/// else the name of its weekday.
String occurrenceSummary(OccurrenceDto o, DateTime today, AppLocalizations l) {
  final d = DateTime.utc(o.date.year, o.date.month, o.date.day);
  final isToday = d == DateTime.utc(today.year, today.month, today.day);
  return slotSummary(isToday ? l.dateToday : weekdayLabel(o.weekday, l), o.start, o.startsAt, o.end, l);
}
