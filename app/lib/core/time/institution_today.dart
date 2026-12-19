import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/institutions/data/institutions_repository.dart';

bool _tzReady = false;

/// The current instant (UTC). Tests override this to fix "now".
final clockProvider = Provider<DateTime Function()>(
  (ref) =>
      () => DateTime.now().toUtc(),
);

/// The calendar date "today" in time zone [tzName], as a date-only local
/// [DateTime]. Unknown zones fall back to UTC+1 (Algeria) and are logged.
DateTime institutionToday(String tzName, {DateTime? nowUtc}) {
  final now = (nowUtc ?? DateTime.now()).toUtc();
  if (!_tzReady) {
    tzdata.initializeTimeZones();
    _tzReady = true;
  }
  try {
    final t = tz.TZDateTime.from(now, tz.getLocation(tzName));
    return DateTime(t.year, t.month, t.day);
  } catch (_) {
    debugPrint('Unknown time zone "$tzName"; falling back to UTC+1');
    final t = now.add(const Duration(hours: 1));
    return DateTime(t.year, t.month, t.day);
  }
}

/// Today's date in institution [iid]'s time zone.
final institutionTodayProvider = FutureProvider.family<DateTime, String>((
  ref,
  iid,
) async {
  final inst = await ref.watch(institutionDetailProvider(iid).future);
  return institutionToday(inst.timezone, nowUtc: ref.read(clockProvider)());
});
