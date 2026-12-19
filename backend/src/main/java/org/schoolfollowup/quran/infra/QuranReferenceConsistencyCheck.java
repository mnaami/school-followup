package org.schoolfollowup.quran.infra;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.domain.SurahInfo;
import org.springframework.beans.factory.SmartInitializingSingleton;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * Fails startup when the seeded reference tables drift from the in-memory structure loaded from the CSVs
 * (the seed migration is versioned, so a later CSV correction would otherwise leave existing databases stale).
 */
@Component
public class QuranReferenceConsistencyCheck implements SmartInitializingSingleton {

    private static final double WEIGHT_TOLERANCE = 1e-9;

    private final JdbcTemplate jdbc;
    private final QuranReference reference;

    public QuranReferenceConsistencyCheck(JdbcTemplate jdbc, QuranReference reference) {
        this.jdbc = jdbc;
        this.reference = reference;
    }

    @Override
    public void afterSingletonsInstantiated() {
        check();
    }

    /** @throws IllegalStateException naming the first mismatch between the database and the CSV data. */
    public void check() {
        for (Riwaya riwaya : Riwaya.values()) {
            check(riwaya, reference.structure(riwaya));
        }
    }

    private void check(Riwaya riwaya, QuranStructure q) {
        String code = riwaya.name();
        expect(code, "riwaya.ayah_count",
            jdbc.queryForObject("select ayah_count from riwaya where code = ?", Integer.class, code),
            q.ayahCount());
        expect(code, "ayah row count",
            jdbc.queryForObject("select count(*) from ayah where riwaya = ?", Integer.class, code),
            q.ayahCount());
        checkSurahs(code, q);
        for (DivisionKind kind : List.of(DivisionKind.JUZ, DivisionKind.HIZB, riwaya.smallDivision())) {
            checkDivisions(code, kind, q.divisions(kind));
        }
        checkWeights(code, riwaya.smallDivision(), q);
    }

    private void checkSurahs(String code, QuranStructure q) {
        Map<Integer, int[]> db = new HashMap<>();
        jdbc.query("select surah_no, ayah_count, first_idx, last_idx from riwaya_surah where riwaya = ?",
            rs -> {
                db.put(rs.getInt(1), new int[] {rs.getInt(2), rs.getInt(3), rs.getInt(4)});
            }, code);
        expect(code, "riwaya_surah row count", db.size(), q.surahs().size());
        for (SurahInfo s : q.surahs()) {
            int[] row = db.get(s.number());
            String what = "surah " + s.number();
            if (row == null) {
                throw mismatch(code, what, "missing", "present");
            }
            expect(code, what + " ayah_count", row[0], s.ayahCount());
            expect(code, what + " first_idx", row[1], s.firstIdx());
            expect(code, what + " last_idx", row[2], s.lastIdx());
        }
    }

    private void checkDivisions(String code, DivisionKind kind, List<Division> expected) {
        Map<Integer, int[]> db = new HashMap<>();
        jdbc.query("select number, start_idx, end_idx from division where riwaya = ? and kind = ?",
            rs -> {
                db.put(rs.getInt(1), new int[] {rs.getInt(2), rs.getInt(3)});
            }, code, kind.name());
        expect(code, kind + " row count", db.size(), expected.size());
        for (Division d : expected) {
            int[] row = db.get(d.number());
            String what = kind + " " + d.number();
            if (row == null) {
                throw mismatch(code, what, "missing", "present");
            }
            expect(code, what + " start_idx", row[0], d.startIdx());
            expect(code, what + " end_idx", row[1], d.endIdx());
        }
    }

    private void checkWeights(String code, DivisionKind small, QuranStructure q) {
        Map<Integer, Double> db = new HashMap<>();
        jdbc.query("""
            select d.number, sum(a.weight)
            from division d
            join ayah a on a.riwaya = d.riwaya and a.idx between d.start_idx and d.end_idx
            where d.riwaya = ? and d.kind = ?
            group by d.number
            """, rs -> {
            db.put(rs.getInt(1), rs.getDouble(2));
        }, code, small.name());
        for (Division d : q.divisions(small)) {
            double expected = 0;
            for (int i = d.startIdx(); i <= d.endIdx(); i++) {
                expected += q.weight(i);
            }
            Double actual = db.get(d.number());
            if (actual == null || Math.abs(actual - expected) > WEIGHT_TOLERANCE) {
                throw mismatch(code, small + " " + d.number() + " weight sum", actual, expected);
            }
        }
    }

    private static void expect(String code, String what, Integer actual, int expected) {
        if (actual == null || actual != expected) {
            throw mismatch(code, what, actual, expected);
        }
    }

    private static IllegalStateException mismatch(String code, String what, Object actual, Object expected) {
        return new IllegalStateException("Quran reference data drift for " + code + ": " + what
            + " is " + actual + " in the database but " + expected + " in the CSV data; "
            + "add a Liquibase changeset that updates the seeded rows (see docs/quran-data.md)");
    }
}
