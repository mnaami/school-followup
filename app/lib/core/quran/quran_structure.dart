/// Dart mirror of the backend's `QuranStructure` (see
/// `backend/.../quran/domain/QuranStructure.java`), built from
/// `GET /api/v1/quran/{riwaya}/structure`. Keep the two structurally close.
library;

enum Riwaya {
  warsh('WARSH', DivisionKind.thumn),
  hafs('HAFS', DivisionKind.rub);

  const Riwaya(this.apiName, this.smallDivision);

  /// The name the API uses (`WARSH`, `HAFS`).
  final String apiName;
  final DivisionKind smallDivision;

  static Riwaya parse(String apiName) =>
      Riwaya.values.firstWhere((r) => r.apiName == apiName, orElse: () => throw ArgumentError('Unknown riwaya: $apiName'));
}

enum DivisionKind {
  juz('JUZ'),
  hizb('HIZB'),
  thumn('THUMN'),
  rub('RUB');

  const DivisionKind(this.apiName);
  final String apiName;

  static DivisionKind parse(String apiName) => DivisionKind.values
      .firstWhere((k) => k.apiName == apiName, orElse: () => throw ArgumentError('Unknown division kind: $apiName'));
}

/// What a student's progress is measured in. `custom` behaves like `small`.
enum TrackingUnit {
  surah,
  juz,
  hizb,
  small,
  custom;

  static TrackingUnit parse(String name) => TrackingUnit.values
      .firstWhere((u) => u.name.toUpperCase() == name.toUpperCase(), orElse: () => throw ArgumentError('Unknown tracking unit: $name'));
}

class SurahInfo {
  const SurahInfo({
    required this.number,
    required this.nameAr,
    required this.nameLatin,
    required this.ayahCount,
    required this.firstIdx,
    required this.lastIdx,
  });

  final int number;
  final String nameAr;
  final String nameLatin;
  final int ayahCount;
  final int firstIdx;
  final int lastIdx;
}

class AyahRef {
  const AyahRef(this.surah, this.ayah);
  final int surah;
  final int ayah;

  @override
  bool operator ==(Object other) => other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);

  @override
  String toString() => '$surah:$ayah';
}

class Division {
  const Division(this.number, this.startIdx, this.endIdx);
  final int number;
  final int startIdx;
  final int endIdx;
  int get ayahCount => endIdx - startIdx + 1;
}

class QuranStructure {
  QuranStructure._(this.riwaya, this.dataVersion, this.surahs, this._divisions, this.ayahCount)
      : _surahOfIdx = List.filled(ayahCount + 1, 0),
        _ayahOfIdx = List.filled(ayahCount + 1, 0) {
    for (final s in surahs) {
      for (var a = 1; a <= s.ayahCount; a++) {
        final idx = s.firstIdx + a - 1;
        if (idx >= 1 && idx <= ayahCount) {
          _surahOfIdx[idx] = s.number;
          _ayahOfIdx[idx] = a;
        }
      }
    }
  }

  /// Parses the API JSON. `divisions` maps each kind to its start indexes; ends are derived.
  factory QuranStructure.fromJson(Map<String, dynamic> json) {
    final riwaya = Riwaya.parse(json['riwaya'] as String);
    final surahs = [
      for (final s in json['surahs'] as List)
        SurahInfo(
          number: (s as Map)['number'] as int,
          nameAr: s['nameAr'] as String,
          nameLatin: s['nameLatin'] as String,
          ayahCount: s['ayahCount'] as int,
          firstIdx: s['firstIdx'] as int,
          lastIdx: s['lastIdx'] as int,
        ),
    ];
    final ayahCount = json['ayahCount'] as int;
    final divisions = <DivisionKind, List<Division>>{};
    (json['divisions'] as Map).forEach((k, v) {
      final starts = (v as List).cast<int>();
      divisions[DivisionKind.parse(k as String)] = [
        for (var i = 0; i < starts.length; i++)
          Division(i + 1, starts[i], i + 1 < starts.length ? starts[i + 1] - 1 : ayahCount),
      ];
    });
    if (surahs.length != 114) {
      throw FormatException('${riwaya.apiName}: expected 114 surahs but found ${surahs.length}');
    }
    if (!divisions.containsKey(riwaya.smallDivision) ||
        !divisions.containsKey(DivisionKind.juz) ||
        !divisions.containsKey(DivisionKind.hizb)) {
      throw FormatException('${riwaya.apiName}: missing division kinds');
    }
    return QuranStructure._(riwaya, json['dataVersion'] as String, surahs, divisions, ayahCount);
  }

  final Riwaya riwaya;
  final String dataVersion;
  final List<SurahInfo> surahs;
  final int ayahCount;
  final Map<DivisionKind, List<Division>> _divisions;
  final List<int> _surahOfIdx;
  final List<int> _ayahOfIdx;

  SurahInfo surah(int number) {
    if (number < 1 || number > surahs.length) throw ArgumentError('No such surah: $number');
    return surahs[number - 1];
  }

  int indexOf(int surah, int ayah) {
    if (surah < 1 || surah > surahs.length) throw ArgumentError('No such surah: $surah');
    final s = surahs[surah - 1];
    if (ayah < 1 || ayah > s.ayahCount) throw ArgumentError('No such ayah: $surah:$ayah');
    return s.firstIdx + ayah - 1;
  }

  AyahRef refOf(int idx) {
    _checkIdx(idx);
    return AyahRef(_surahOfIdx[idx], _ayahOfIdx[idx]);
  }

  List<Division> divisions(DivisionKind kind) {
    final list = _divisions[kind];
    if (list == null) throw ArgumentError('Division kind $kind is not defined for $riwaya');
    return list;
  }

  /// Binary search, as in the backend.
  Division divisionContaining(DivisionKind kind, int idx) {
    _checkIdx(idx);
    final list = divisions(kind);
    var lo = 0;
    var hi = list.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (list[mid].startIdx <= idx) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return list[lo];
  }

  void _checkIdx(int idx) {
    if (idx < 1 || idx > ayahCount) throw ArgumentError('Ayah index out of range 1..$ayahCount: $idx');
  }
}
