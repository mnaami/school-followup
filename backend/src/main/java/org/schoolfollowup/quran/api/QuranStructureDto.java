package org.schoolfollowup.quran.api;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.SurahInfo;

/** JSON contract consumed by the mobile client; {@code divisions} maps each kind to its start indexes. */
public record QuranStructureDto(
    String riwaya,
    int ayahCount,
    String smallDivision,
    List<SurahInfo> surahs,
    Map<DivisionKind, List<Integer>> divisions) {

    public static QuranStructureDto from(QuranStructure structure) {
        DivisionKind small = structure.riwaya().smallDivision();
        Map<DivisionKind, List<Integer>> starts = new LinkedHashMap<>();
        for (DivisionKind kind : List.of(DivisionKind.JUZ, DivisionKind.HIZB, small)) {
            starts.put(kind, structure.divisions(kind).stream().map(Division::startIdx).toList());
        }
        return new QuranStructureDto(
            structure.riwaya().name(), structure.ayahCount(), small.name(), structure.surahs(), starts);
    }
}
