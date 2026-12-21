package org.schoolfollowup.common.i18n;

import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * The language of the current HTTP request, which the app sends as {@value #HEADER}. Not {@code Accept-Language}:
 * browsers send that by themselves, so an older web client would get labels in the browser's language.
 */
public final class RequestLanguage {

    public static final String HEADER = "X-App-Language";

    private RequestLanguage() {}

    /** The default language outside a request, and when the header is missing or not a supported language. */
    public static AppLanguage current() {
        return RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes a
            ? AppLanguage.of(a.getRequest().getHeader(HEADER))
            : AppLanguage.DEFAULT;
    }
}
