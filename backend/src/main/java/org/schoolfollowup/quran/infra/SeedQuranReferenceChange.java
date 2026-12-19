package org.schoolfollowup.quran.infra;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;
import liquibase.change.custom.CustomTaskChange;
import liquibase.database.Database;
import liquibase.database.jvm.JdbcConnection;
import liquibase.exception.CustomChangeException;
import liquibase.exception.ValidationErrors;
import liquibase.resource.ResourceAccessor;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.domain.SurahInfo;
import org.springframework.core.io.DefaultResourceLoader;
import org.springframework.core.io.ResourceLoader;

public class SeedQuranReferenceChange implements CustomTaskChange {

    @Override
    public void execute(Database database) throws CustomChangeException {
        try {
            seed(((JdbcConnection) database.getConnection()).getUnderlyingConnection());
        } catch (Exception e) {
            throw new CustomChangeException("Seeding Quran reference data failed", e);
        }
    }

    @Override
    public String getConfirmationMessage() {
        return "Quran reference data seeded";
    }

    @Override
    public void setUp() {
    }

    @Override
    public void setFileOpener(ResourceAccessor resourceAccessor) {
    }

    @Override
    public ValidationErrors validate(Database database) {
        return new ValidationErrors();
    }

    private void seed(Connection conn) throws Exception {
        ResourceLoader loader = new DefaultResourceLoader();

        QuranStructure warsh = QuranCsvLoader.load(Riwaya.WARSH, loader);
        try (PreparedStatement ps = conn.prepareStatement(
                "insert into surah (number, name_ar, name_latin, revelation) values (?, ?, ?, ?)")) {
            for (SurahInfo s : warsh.surahs()) {
                ps.setInt(1, s.number());
                ps.setString(2, s.nameAr());
                ps.setString(3, s.nameLatin());
                ps.setString(4, s.revelation());
                ps.addBatch();
            }
            ps.executeBatch();
        }

        for (Riwaya r : Riwaya.values()) {
            QuranStructure q = QuranCsvLoader.load(r, loader);
            String code = r.name();

            try (PreparedStatement ps = conn.prepareStatement(
                    "insert into riwaya_surah (riwaya, surah_no, ayah_count, first_idx, last_idx) values (?, ?, ?, ?, ?)")) {
                for (SurahInfo s : q.surahs()) {
                    ps.setString(1, code);
                    ps.setInt(2, s.number());
                    ps.setInt(3, s.ayahCount());
                    ps.setInt(4, s.firstIdx());
                    ps.setInt(5, s.lastIdx());
                    ps.addBatch();
                }
                ps.executeBatch();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "insert into ayah (riwaya, idx, surah_no, ayah_no, weight) values (?, ?, ?, ?, ?)")) {
                for (int i = 1; i <= q.ayahCount(); i++) {
                    var ref = q.refOf(i);
                    ps.setString(1, code);
                    ps.setInt(2, i);
                    ps.setInt(3, ref.surah());
                    ps.setInt(4, ref.ayah());
                    ps.setDouble(5, q.weight(i));
                    ps.addBatch();
                }
                ps.executeBatch();
            }

            try (PreparedStatement ps = conn.prepareStatement(
                    "insert into division (riwaya, kind, number, start_idx, end_idx) values (?, ?, ?, ?, ?)")) {
                for (DivisionKind kind : List.of(DivisionKind.JUZ, DivisionKind.HIZB, r.smallDivision())) {
                    for (Division d : q.divisions(kind)) {
                        ps.setString(1, code);
                        ps.setString(2, kind.name());
                        ps.setInt(3, d.number());
                        ps.setInt(4, d.startIdx());
                        ps.setInt(5, d.endIdx());
                        ps.addBatch();
                    }
                }
                ps.executeBatch();
            }
        }
    }
}
