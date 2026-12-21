import '../../l10n/app_localizations.dart';

/// Hizb counts: one decimal with a trailing `.0` dropped (`37.0` → `37`,
/// `2.5` → `2.5`). Western digits. Rounds half up on the decimal reading, so
/// `2.55` → `2.6` (`toStringAsFixed` would give `2.5` from the binary value).
String formatHizb(num value) {
  final tenths = (value * 10).round();
  final s = (tenths / 10 + 0.0).toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

/// A hizb count with its Arabic counted-noun form: «حزب واحد», «حزبان»,
/// «3 أحزاب», «11 حزبًا», «100 حزب». A fraction reads as the plain singular
/// («0.6 حزب»). Rounded to the shown tenth before the form is chosen.
String formatHizbCount(num value, AppLocalizations l) {
  final tenths = (value * 10).round();
  if (tenths % 10 == 0) return l.hizbCount(tenths ~/ 10);
  return l.hizbCountDecimal(formatHizb(value));
}
