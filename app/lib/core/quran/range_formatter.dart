import '../../l10n/app_localizations.dart';
import 'quran_structure.dart';

/// The Arabic name in Arabic, the Latin transliteration in any other language.
String surahName(SurahInfo s, AppLocalizations l) => l.localeName == 'ar' ? s.nameAr : s.nameLatin;

/// Formats an ayah range as the label teachers and parents read, in the language of [AppLocalizations].
/// Port of `backend/.../progress/domain/RangeFormatter.java`; both must pass
/// every row of `fixtures/range-format.json`. Keep the two structurally close.
abstract final class RangeFormatter {
  static const _dash = '\u2013';
  static const _spacedDash = ' $_dash ';

  static String format(QuranStructure q, TrackingUnit unit, int from, int to, AppLocalizations l) {
    if (from < 1 || to > q.ayahCount) {
      throw ArgumentError('Ayah range $from..$to outside 1..${q.ayahCount}');
    }
    if (unit == TrackingUnit.surah) {
      return _wholeSurahs(q, from, to, l) ?? _divisions(q, unit, from, to, l) ?? _ayahs(q, from, to, l);
    }
    return _divisions(q, unit, from, to, l) ?? _wholeSurahs(q, from, to, l) ?? _ayahs(q, from, to, l);
  }

  static String? _wholeSurahs(QuranStructure q, int from, int to, AppLocalizations l) {
    final f = q.refOf(from);
    final t = q.refOf(to);
    if (f.ayah != 1 || t.ayah != q.surah(t.surah).ayahCount) return null;
    if (f.surah == t.surah) return l.rangeSurah(surahName(q.surah(f.surah), l));
    return '${l.rangeSurah(surahName(q.surah(f.surah), l))}$_spacedDash${l.rangeSurah(surahName(q.surah(t.surah), l))}';
  }

  static String? _divisions(QuranStructure q, TrackingUnit unit, int from, int to, AppLocalizations l) {
    if (unit == TrackingUnit.juz) {
      final d = _wholeDivisions(q, DivisionKind.juz, from, to);
      if (d != null) return l.rangeJuz(_range(d.$1.number, d.$2.number));
    }
    final hizb = _wholeDivisions(q, DivisionKind.hizb, from, to);
    if (hizb != null) return l.rangeHizb(_range(hizb.$1.number, hizb.$2.number));

    final small = q.riwaya.smallDivision;
    final perHizb = small == DivisionKind.thumn ? 8 : 4;
    final part = small == DivisionKind.thumn ? l.rangeThumn : l.rangeRub;
    final d = _wholeDivisions(q, small, from, to);
    if (d == null) return null;
    final h1 = (d.$1.number - 1) ~/ perHizb + 1;
    final i1 = (d.$1.number - 1) % perHizb + 1;
    final h2 = (d.$2.number - 1) ~/ perHizb + 1;
    final i2 = (d.$2.number - 1) % perHizb + 1;
    if (h1 == h2) return '${l.rangeHizb('$h1')}${l.listSeparator}${part(_range(i1, i2))}';
    return '${l.rangeHizb('$h1')} ${part('$i1')}$_spacedDash${l.rangeHizb('$h2')} ${part('$i2')}';
  }

  /// First and last division of [kind] when the range starts on a division start and ends on a division end.
  static (Division, Division)? _wholeDivisions(QuranStructure q, DivisionKind kind, int from, int to) {
    final first = q.divisionContaining(kind, from);
    final last = q.divisionContaining(kind, to);
    if (first.startIdx == from && last.endIdx == to) return (first, last);
    return null;
  }

  static String _range(int a, int b) => a == b ? '$a' : '$a$_dash$b';

  static String _ayahs(QuranStructure q, int from, int to, AppLocalizations l) {
    final f = q.refOf(from);
    final t = q.refOf(to);
    final s1 = q.surah(f.surah);
    if (f.surah == t.surah) return '${surahName(s1, l)} ${_range(f.ayah, t.ayah)}';
    return '${surahName(s1, l)} ${f.ayah}$_spacedDash${surahName(q.surah(t.surah), l)} ${t.ayah}';
  }
}
