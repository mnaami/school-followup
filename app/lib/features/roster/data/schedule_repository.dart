import 'package:api_client/api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/api.dart';
import '../../home/data/home_repository.dart' show parentHomeProvider, staffHomeProvider;
import 'roster_repository.dart' show classesProvider;

part 'schedule_repository.g.dart';

/// The institution's wilaya and corrections, with the wilayas to choose from.
typedef PrayerSettings = ({PrayerSettingsResponse settings, List<WilayaDto> wilayas});

@riverpod
Future<PrayerSettings> prayerSettings(Ref ref, String iid) async {
  final api = ref.watch(apiClientProvider).getScheduleApi();
  final settings = api.getPrayerSettings(iid: iid);
  final wilayas = api.listWilayas();
  // Not the records' `.wait`: its ParallelWaitError would hide the
  // DioException from the retry policy and the problem mapper.
  await Future.wait([settings, wilayas]);
  return (settings: (await settings).data!, wilayas: (await wilayas).data!.toList());
}

/// Writes schedules and prayer settings; refreshes the classes and homes that
/// show them.
class ScheduleRepository {
  ScheduleRepository(this._ref);

  final Ref _ref;

  ScheduleApi get _api => _ref.read(apiClientProvider).getScheduleApi();

  void _schedulesChanged(String iid) {
    _ref.invalidate(classesProvider(iid));
    _ref.invalidate(staffHomeProvider(iid));
    _ref.invalidate(parentHomeProvider);
  }

  /// Replaces the whole weekly schedule of class [cid]; an empty list clears it.
  Future<void> setClassSchedule(String iid, String cid, Iterable<SlotDto> slots) async {
    await _api.setClassSchedule(
      iid: iid,
      cid: cid,
      scheduleRequest: ScheduleRequest((b) => b.slots.replace(slots)),
    );
    _schedulesChanged(iid);
  }

  /// [wilaya] null clears it; [corrections] in minutes by prayer.
  Future<void> updatePrayerSettings(
    String iid, {
    required String? wilaya,
    required Map<PointDtoPrayerEnum, int> corrections,
  }) async {
    await _api.updatePrayerSettings(
      iid: iid,
      prayerSettingsRequest: PrayerSettingsRequest(
        (b) => b
          ..wilaya = wilaya
          ..corrections.replace({for (final e in corrections.entries) e.key.name: e.value}),
      ),
    );
    _schedulesChanged(iid);
  }
}

final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) => ScheduleRepository(ref));
