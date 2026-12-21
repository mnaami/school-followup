package org.schoolfollowup.common.i18n;

import java.util.List;
import java.util.Locale;
import org.jspecify.annotations.Nullable;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * The language of the current HTTP request, which the app sends as {@code Accept-Language}. Read here rather than
 * through Spring's locale resolver so that nothing else (validation messages, formats) changes with it.
 */
public final class RequestLanguage {

    private RequestLanguage() {}

    /** The default language outside a request. */
    public static AppLanguage current() {
        return RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes a
            ? parse(a.getRequest().getHeader("Accept-Language"))
            : AppLanguage.DEFAULT;
    }

    /** The most preferred language of the header; the default when it is missing, malformed or not supported. */
    static AppLanguage parse(@Nullable String header) {
        if (header == null || header.isBlank()) {
            return AppLanguage.DEFAULT;
        }
        try {
            List<Locale.LanguageRange> ranges = Locale.LanguageRange.parse(header);
            return ranges.isEmpty() ? AppLanguage.DEFAULT
                : AppLanguage.of(Locale.forLanguageTag(ranges.get(0).getRange()).getLanguage());
        } catch (IllegalArgumentException e) {
            return AppLanguage.DEFAULT;
        }
    }
}
