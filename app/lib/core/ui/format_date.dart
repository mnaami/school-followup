import '../../l10n/app_localizations.dart';

/// «اليوم», «أمس», a weekday name within the last 6 days (when [weekdays]),
/// else `yyyy-MM-dd`. [date] and [today] are date-only calendar days.
String formatRelativeDate(
  DateTime date,
  DateTime today,
  AppLocalizations l, {
  bool weekdays = true,
}) {
  final diff = DateTime.utc(today.year, today.month, today.day)
      .difference(DateTime.utc(date.year, date.month, date.day))
      .inDays;
  if (diff == 0) return l.dateToday;
  if (diff == 1) return l.dateYesterday;
  if (weekdays && diff > 1 && diff <= 6) {
    return weekdayLabel(date.weekday, l);
  }
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

/// «الثلاثاء» for an ISO [weekday] (1 = Monday … 7 = Sunday).
String weekdayLabel(int weekday, AppLocalizations l) => switch (weekday) {
  DateTime.monday => l.weekdayMonday,
  DateTime.tuesday => l.weekdayTuesday,
  DateTime.wednesday => l.weekdayWednesday,
  DateTime.thursday => l.weekdayThursday,
  DateTime.friday => l.weekdayFriday,
  DateTime.saturday => l.weekdaySaturday,
  _ => l.weekdaySunday,
};
