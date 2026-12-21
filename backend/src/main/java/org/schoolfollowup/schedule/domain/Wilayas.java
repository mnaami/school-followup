package org.schoolfollowup.schedule.domain;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.core.io.ClassPathResource;

/** The 69 wilayas (geo/wilayas.csv, see docs/prayer-hours.md), read once when the class is first used. */
public final class Wilayas {

    public record Wilaya(String code, String nameAr, String nameLatin, double lat, double lon) {}

    private static final String RESOURCE = "geo/wilayas.csv";
    private static final int COUNT = 69;
    private static final List<Wilaya> ALL = read();
    private static final Map<String, Wilaya> BY_CODE =
        ALL.stream().collect(Collectors.toUnmodifiableMap(Wilaya::code, Function.identity()));

    private Wilayas() {}

    public static List<Wilaya> all() {
        return ALL;
    }

    public static Optional<Wilaya> find(String code) {
        return Optional.ofNullable(code).map(BY_CODE::get);
    }

    private static List<Wilaya> read() {
        List<Wilaya> list = new ArrayList<>();
        try (InputStream in = new ClassPathResource(RESOURCE).getInputStream();
             BufferedReader r = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
            String line = r.readLine();
            if (line == null || !line.equals("code,name_ar,name_latin,lat,lon")) {
                throw new IllegalStateException(RESOURCE + ": unexpected header " + line);
            }
            while ((line = r.readLine()) != null) {
                if (line.isBlank()) {
                    continue;
                }
                String[] c = line.split(",", -1);
                if (c.length != 5 || !c[0].matches("\\d\\d")) {
                    throw new IllegalStateException(RESOURCE + ": bad row " + line);
                }
                list.add(new Wilaya(c[0], c[1], c[2], Double.parseDouble(c[3]), Double.parseDouble(c[4])));
            }
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        if (list.size() != COUNT) {
            throw new IllegalStateException(RESOURCE + ": expected " + COUNT + " rows, found " + list.size());
        }
        return List.copyOf(list);
    }
}
