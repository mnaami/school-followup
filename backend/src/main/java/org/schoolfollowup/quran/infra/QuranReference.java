package org.schoolfollowup.quran.infra;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.EnumMap;
import java.util.HexFormat;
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

    private final Map<Riwaya, String> dataVersions = new EnumMap<>(Riwaya.class);

    public QuranReference(ResourceLoader resourceLoader) {
        for (Riwaya r : Riwaya.values()) {
            structures.put(r, QuranCsvLoader.load(r, resourceLoader));
            dataVersions.put(r, hash(r, resourceLoader));
        }
    }

    /** Hex SHA-256 of the riwaya's CSV bytes (surahs, surah ayahs, divisions), computed once at startup. */
    public String dataVersion(Riwaya riwaya) {
        return dataVersions.get(riwaya);
    }

    private static String hash(Riwaya riwaya, ResourceLoader resourceLoader) {
        String dir = "classpath:quran/" + riwaya.name().toLowerCase() + "/";
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            for (String path : new String[] {"classpath:quran/surahs.csv", dir + "surah_ayahs.csv",
                dir + "divisions.csv"}) {
                try (InputStream in = resourceLoader.getResource(path).getInputStream()) {
                    digest.update(in.readAllBytes());
                }
            }
            return HexFormat.of().formatHex(digest.digest());
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    public QuranStructure structure(Riwaya riwaya) {
        return structures.get(riwaya);
    }

    public Optional<QuranStructure> find(String code) {
        return Riwaya.parse(code).map(this::structure);
    }
}
