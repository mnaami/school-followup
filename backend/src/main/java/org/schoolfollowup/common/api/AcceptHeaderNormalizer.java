package org.schoolfollowup.common.api;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import org.springframework.http.MediaType;

/**
 * Repairs Accept headers that Spring Framework 7 rejects as a whole. Prometheus 3.x repeats the {@code escaping}
 * parameter in one media range; Spring then treats the entire header as invalid and answers 406.
 *
 * <p>A header that already parses is returned as is. Otherwise each media range keeps only the first occurrence of
 * each parameter (names compared ignoring case); a range that still does not parse is dropped. If nothing is left,
 * the result is {@code *}{@code /*}. Never throws.
 */
public final class AcceptHeaderNormalizer {

    static final String ANY = "*/*";

    private AcceptHeaderNormalizer() {
    }

    public static String normalize(String header) {
        if (header == null || header.isBlank()) {
            return ANY;
        }
        if (parses(header)) {
            return header;
        }
        List<String> kept = new ArrayList<>();
        for (String range : split(header, ',')) {
            String repaired = dropDuplicateParameters(range);
            if (repaired != null && parsesAsOne(repaired)) {
                kept.add(repaired);
            }
        }
        return kept.isEmpty() ? ANY : String.join(",", kept);
    }

    private static String dropDuplicateParameters(String range) {
        List<String> parts = split(range, ';');
        if (parts.isEmpty() || parts.getFirst().isEmpty()) {
            return null;
        }
        StringBuilder out = new StringBuilder(parts.getFirst());
        Set<String> seen = new HashSet<>();
        for (String param : parts.subList(1, parts.size())) {
            if (param.isEmpty()) {
                continue;
            }
            int eq = param.indexOf('=');
            String name = (eq < 0 ? param : param.substring(0, eq)).trim().toLowerCase(Locale.ROOT);
            if (seen.add(name)) {
                out.append(';').append(param);
            }
        }
        return out.toString();
    }

    private static boolean parses(String header) {
        try {
            return !MediaType.parseMediaTypes(header).isEmpty();
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    private static boolean parsesAsOne(String range) {
        try {
            MediaType.parseMediaType(range);
            return true;
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    /** Splits on {@code separator} outside double quotes, trimming each part; empty parts are kept. */
    private static List<String> split(String value, char separator) {
        List<String> parts = new ArrayList<>();
        StringBuilder current = new StringBuilder();
        boolean quoted = false;
        for (int i = 0; i < value.length(); i++) {
            char c = value.charAt(i);
            if (c == '\\' && quoted && i + 1 < value.length()) {
                current.append(c).append(value.charAt(++i));
                continue;
            }
            if (c == '"') {
                quoted = !quoted;
            }
            if (c == separator && !quoted) {
                parts.add(current.toString().trim());
                current.setLength(0);
            } else {
                current.append(c);
            }
        }
        parts.add(current.toString().trim());
        return parts;
    }
}
