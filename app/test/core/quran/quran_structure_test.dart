import 'package:flutter_test/flutter_test.dart';
import 'package:school_followup/core/quran/quran_structure.dart';

import 'structure_fixtures.dart';

void main() {
  test('divisionContainingBoundaries', () {
    final q = loadStructure(Riwaya.warsh);
    final hizbs = q.divisions(DivisionKind.hizb);
    expect(hizbs, hasLength(60));
    expect(q.divisionContaining(DivisionKind.hizb, 1).number, 1);
    expect(q.divisionContaining(DivisionKind.hizb, q.ayahCount).number, 60);
    for (final d in hizbs) {
      expect(q.divisionContaining(DivisionKind.hizb, d.startIdx).number, d.number);
      expect(q.divisionContaining(DivisionKind.hizb, d.endIdx).number, d.number);
    }
    expect(hizbs.first.startIdx, 1);
    expect(hizbs.last.endIdx, q.ayahCount);
    expect(() => q.divisionContaining(DivisionKind.hizb, 0), throwsArgumentError);
    expect(() => q.divisionContaining(DivisionKind.hizb, q.ayahCount + 1), throwsArgumentError);
  });

  test('small division depends on the riwaya', () {
    final warsh = loadStructure(Riwaya.warsh);
    final hafs = loadStructure(Riwaya.hafs);
    expect(warsh.divisions(DivisionKind.thumn), hasLength(480));
    expect(hafs.divisions(DivisionKind.rub), hasLength(240));
    expect(() => warsh.divisions(DivisionKind.rub), throwsArgumentError);
    expect(hafs.ayahCount, 6236);
    expect(warsh.ayahCount, 6214);
  });

  test('indexOf and refOf are inverse', () {
    final q = loadStructure(Riwaya.hafs);
    for (var i = 1; i <= q.ayahCount; i++) {
      final r = q.refOf(i);
      expect(q.indexOf(r.surah, r.ayah), i);
    }
    expect(() => q.indexOf(115, 1), throwsArgumentError);
    expect(() => q.indexOf(1, 8), throwsArgumentError);
  });
}
