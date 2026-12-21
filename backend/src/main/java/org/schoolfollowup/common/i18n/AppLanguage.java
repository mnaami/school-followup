package org.schoolfollowup.common.i18n;

import java.util.Arrays;
import java.util.Locale;
import java.util.Optional;
import org.jspecify.annotations.Nullable;

/**
 * The languages users can read. To add one: a constant here, {@code i18n/messages_<code>.properties}, and the
 * matching files in the app.
 */
public enum AppLanguage {
    AR, EN;

    /** Everyone's language until they choose another. */
    public static final AppLanguage DEFAULT = AR;

    /** The lower-case code stored in {@code app_user.locale} and used in the API. */
    public String code() {
        return name().toLowerCase(Locale.ROOT);
    }

    /** The language with exactly this code. */
    public static Optional<AppLanguage> supported(@Nullable String code) {
        return Arrays.stream(values()).filter(l -> l.code().equals(code)).findFirst();
    }

    /** The language of a stored code; anything unknown is the default. */
    public static AppLanguage of(@Nullable String code) {
        return supported(code).orElse(DEFAULT);
    }
}
