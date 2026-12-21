import 'package:api_client/api_client.dart';

import '../../l10n/app_localizations.dart';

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

/// The hours beside [slotLine]: «17:39 – 19:03», or «06:23» without an end.
/// Null when they add nothing: clock times only, or a prayer whose hour is
/// unknown because the institution has no wilaya.
String? slotHours(PointDto start, String? startsAt, PointDto? end, String? endsAt, AppLocalizations l) {
  final calculated = (start.prayer != null && startsAt != null) || (end?.prayer != null && endsAt != null);
  if (!calculated || startsAt == null) return null;
  return isolateLtr(end == null || endsAt == null ? startsAt : l.slotHoursRange(startsAt, endsAt));
}

/// Whether a prayer of the slot has no calculated hour: no wilaya is set.
bool slotMissesHours(PointDto start, String? startsAt, PointDto? end, String? endsAt) =>
    (start.prayer != null && startsAt == null) || (end?.prayer != null && endsAt == null);
