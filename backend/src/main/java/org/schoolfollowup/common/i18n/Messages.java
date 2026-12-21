package org.schoolfollowup.common.i18n;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.EnumMap;
import java.util.Map;
import java.util.Properties;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** The texts the backend writes for people, from {@code i18n/messages_<code>.properties} (UTF-8). */
public final class Messages {

    private static final Pattern PLACEHOLDER = Pattern.compile("\\{(\\d)}");
    private static final Map<AppLanguage, Properties> TEXTS = new EnumMap<>(AppLanguage.class);

    static {
        for (AppLanguage l : AppLanguage.values()) {
            TEXTS.put(l, load(l));
        }
    }

    private Messages() {}

    /**
     * The text for {@code key} with {@code {0}}, {@code {1}}… replaced. Arguments go in as they are: one that itself
     * looks like a placeholder is never expanded.
     */
    public static String get(AppLanguage language, String key, Object... args) {
        String template = TEXTS.get(language).getProperty(key);
        if (template == null) {
            throw new IllegalArgumentException("No " + language.code() + " text for " + key);
        }
        return PLACEHOLDER.matcher(template).replaceAll(
            m -> Matcher.quoteReplacement(String.valueOf(args[Integer.parseInt(m.group(1))])));
    }

    static Properties texts(AppLanguage language) {
        return TEXTS.get(language);
    }

    private static Properties load(AppLanguage language) {
        String path = "/i18n/messages_" + language.code() + ".properties";
        try (InputStream in = Messages.class.getResourceAsStream(path)) {
            if (in == null) {
                throw new IllegalStateException("Missing " + path);
            }
            Properties p = new Properties();
            p.load(new InputStreamReader(in, StandardCharsets.UTF_8));
            return p;
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }
}
