package org.schoolfollowup.quran.infra;

import java.util.EnumMap;
import java.util.Map;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.ResourceLoader;

@Configuration
public class QuranReferenceConfig {

    @Bean
    public Map<Riwaya, QuranStructure> quranStructures(ResourceLoader resourceLoader) {
        Map<Riwaya, QuranStructure> map = new EnumMap<>(Riwaya.class);
        for (Riwaya r : Riwaya.values()) {
            map.put(r, QuranCsvLoader.load(r, resourceLoader));
        }
        return Map.copyOf(map);
    }
}
