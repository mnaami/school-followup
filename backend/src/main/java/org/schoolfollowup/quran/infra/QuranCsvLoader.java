package org.schoolfollowup.quran.infra;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.Reader;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import org.schoolfollowup.quran.domain.Division;
import org.schoolfollowup.quran.domain.DivisionKind;
import org.schoolfollowup.quran.domain.QuranDataException;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.domain.Riwaya;
import org.schoolfollowup.quran.domain.SurahInfo;
import org.springframework.core.io.ResourceLoader;

public final class QuranCsvLoader {

    private QuranCsvLoader() {
    }

    public static QuranStructure load(Riwaya riwaya, ResourceLoader resourceLoader) {
        String dir = "classpath:quran/" + riwaya.name().toLowerCase() + "/";
        try (Reader surahs = open(resourceLoader, "classpath:quran/surahs.csv");
             Reader ayahs = open(resourceLoader, dir + "surah_ayahs.csv");
             Reader divisions = open(resourceLoader, dir + "divisions.csv")) {
            return load(riwaya, surahs, ayahs, divisions);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    public static QuranStructure load(Riwaya riwaya, Reader surahs, Reader surahAyahs, Reader divisions) {
        List<String[]> surahRows = rows(surahs, 4, "surahs.csv");
        List<String[]> ayahRows = rows(surahAyahs, 2, "surah_ayahs.csv");
        List<String[]> divisionRows = rows(divisions, 4, "divisions.csv");
        if (surahRows.size() != ayahRows.size()) {
            throw new QuranDataException(riwaya + ": surahs.csv has " + surahRows.size()
                + " rows but surah_ayahs.csv has " + ayahRows.size() + " (expected 114)");
        }
        List<SurahInfo> surahList = new ArrayList<>();
        int next = 1;
        for (int i = 0; i < surahRows.size(); i++) {
            String[] s = surahRows.get(i);
            String[] a = ayahRows.get(i);
            int number = toInt(s[0], "surahs.csv");
            if (toInt(a[0], "surah_ayahs.csv") != number) {
                throw new QuranDataException(riwaya + ": surah_ayahs.csv row " + (i + 1)
                    + " is for surah " + a[0] + " but expected " + number);
            }
            int count = toInt(a[1], "surah_ayahs.csv");
            surahList.add(new SurahInfo(number, s[1], s[2], s[3], count, next, next + count - 1));
            next += count;
        }
        int total = next - 1;
        Map<DivisionKind, List<int[]>> starts = new EnumMap<>(DivisionKind.class);
        Map<Integer, SurahInfo> bySurah = new HashMap<>();
        surahList.forEach(s -> bySurah.put(s.number(), s));
        for (String[] r : divisionRows) {
            DivisionKind kind;
            try {
                kind = DivisionKind.valueOf(r[0].toUpperCase(Locale.ROOT));
            } catch (IllegalArgumentException e) {
                throw new QuranDataException(riwaya + ": unknown division kind " + r[0]);
            }
            int number = toInt(r[1], "divisions.csv");
            int surah = toInt(r[2], "divisions.csv");
            int ayah = toInt(r[3], "divisions.csv");
            SurahInfo info = bySurah.get(surah);
            if (info == null || ayah < 1 || ayah > info.ayahCount()) {
                throw new QuranDataException(riwaya + ": " + kind + " " + number
                    + " starts at nonexistent ayah " + surah + ":" + ayah);
            }
            starts.computeIfAbsent(kind, k -> new ArrayList<>())
                .add(new int[] {number, info.firstIdx() + ayah - 1});
        }
        Map<DivisionKind, List<Division>> result = new EnumMap<>(DivisionKind.class);
        starts.forEach((kind, list) -> {
            List<Division> divs = new ArrayList<>();
            for (int i = 0; i < list.size(); i++) {
                int start = list.get(i)[1];
                int end = i + 1 < list.size() ? list.get(i + 1)[1] - 1 : total;
                divs.add(new Division(kind, list.get(i)[0], start, end));
            }
            result.put(kind, divs);
        });
        return QuranStructure.of(riwaya, surahList, result);
    }

    private static Reader open(ResourceLoader rl, String location) throws IOException {
        return new InputStreamReader(rl.getResource(location).getInputStream(), StandardCharsets.UTF_8);
    }

    private static List<String[]> rows(Reader reader, int columns, String file) {
        List<String[]> out = new ArrayList<>();
        try {
            BufferedReader br = new BufferedReader(reader);
            String line = br.readLine();
            boolean header = true;
            while (line != null) {
                if (header && line.startsWith("\uFEFF")) {
                    line = line.substring(1);
                }
                if (header) {
                    header = false;
                } else if (!line.isBlank()) {
                    String[] parts = line.split(",");
                    if (parts.length < columns) {
                        throw new QuranDataException(file + ": expected " + columns + " columns in '" + line + "'");
                    }
                    for (int i = 0; i < parts.length; i++) {
                        parts[i] = parts[i].trim();
                    }
                    out.add(parts);
                }
                line = br.readLine();
            }
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        return out;
    }

    private static int toInt(String value, String file) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            throw new QuranDataException(file + ": not a number: '" + value + "'", e);
        }
    }
}
