package org.schoolfollowup.quran.infra;

import java.util.EnumMap;
import java.util.Map;
import java.util.Optional;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.springframework.core.io.ResourceLoader;
import org.springframework.stereotype.Component;

/** In-memory Quran reference data for every riwaya, loaded once at startup (fails fast if any is invalid). */
@Component
public class QuranReference {

    private final Map<Riwaya, QuranStructure> structures = new EnumMap<>(Riwaya.class);

    public QuranReference(ResourceLoader resourceLoader) {
        for (Riwaya r : Riwaya.values()) {
            structures.put(r, QuranCsvLoader.load(r, resourceLoader));
        }
    }

    public QuranStructure structure(Riwaya riwaya) {
        return structures.get(riwaya);
    }

    public Optional<QuranStructure> find(String code) {
        return Riwaya.parse(code).map(this::structure);
    }
}
