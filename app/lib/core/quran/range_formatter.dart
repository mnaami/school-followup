import 'quran_structure.dart';

/// Formats an ayah range as the Arabic label teachers and parents read.
/// Port of `backend/.../progress/domain/RangeFormatter.java`; both must pass
/// every row of `fixtures/range-format.json`. Keep the two structurally close.
abstract final class RangeFormatter {
  static const _dash = '\u2013';
  static const _spacedDash = ' $_dash ';
  static const _comma = '\u060C ';

  static String format(QuranStructure q, TrackingUnit unit, int from, int to) {
    if (from < 1 || to > q.ayahCount) {
      throw ArgumentError('Ayah range $from..$to outside 1..${q.ayahCount}');
    }
    if (unit == TrackingUnit.surah) {
      return _wholeSurahs(q, from, to) ?? _divisions(q, unit, from, to) ?? _ayahs(q, from, to);
    }
    return _divisions(q, unit, from, to) ?? _wholeSurahs(q, from, to) ?? _ayahs(q, from, to);
  }

  static String? _wholeSurahs(QuranStructure q, int from, int to) {
    final f = q.refOf(from);
    final t = q.refOf(to);
    if (f.ayah != 1 || t.ayah != q.surah(t.surah).ayahCount) return null;
    if (f.surah == t.surah) return 'سورة ${q.surah(f.surah).nameAr}';
    return 'سورة ${q.surah(f.surah).nameAr}$_spacedDashسورة ${q.surah(t.surah).nameAr}';
  }

  static String? _divisions(QuranStructure q, TrackingUnit unit, int from, int to) {
    if (unit == TrackingUnit.juz) {
      final d = _wholeDivisions(q, DivisionKind.juz, from, to);
      if (d != null) return _range('الجزء ', d.$1.number, d.$2.number);
    }
    final hizb = _wholeDivisions(q, DivisionKind.hizb, from, to);
    if (hizb != null) return _range('الحزب ', hizb.$1.number, hizb.$2.number);

    final small = q.riwaya.smallDivision;
    final perHizb = small == DivisionKind.thumn ? 8 : 4;
    final label = small == DivisionKind.thumn ? 'الثمن' : 'الربع';
    final d = _wholeDivisions(q, small, from, to);
    if (d == null) return null;
    final h1 = (d.$1.number - 1) ~/ perHizb + 1;
    final i1 = (d.$1.number - 1) % perHizb + 1;
    final h2 = (d.$2.number - 1) ~/ perHizb + 1;
    final i2 = (d.$2.number - 1) % perHizb + 1;
    if (h1 == h2) return 'الحزب $h1$_comma${_range('$label ', i1, i2)}';
    return 'الحزب $h1 $label $i1$_spacedDashالحزب $h2 $label $i2';
  }

  /// First and last division of [kind] when the range starts on a division start and ends on a division end.
  static (Division, Division)? _wholeDivisions(QuranStructure q, DivisionKind kind, int from, int to) {
    final first = q.divisionContaining(kind, from);
    final last = q.divisionContaining(kind, to);
    if (first.startIdx == from && last.endIdx == to) return (first, last);
    return null;
  }

  static String _range(String prefix, int a, int b) => a == b ? '$prefix$a' : '$prefix$a$_dash$b';

  static String _ayahs(QuranStructure q, int from, int to) {
    final f = q.refOf(from);
    final t = q.refOf(to);
    final s1 = q.surah(f.surah);
    if (f.surah == t.surah) return '${s1.nameAr} ${_range('', f.ayah, t.ayah)}';
    return '${s1.nameAr} ${f.ayah}$_spacedDash${q.surah(t.surah).nameAr} ${t.ayah}';
  }
}
