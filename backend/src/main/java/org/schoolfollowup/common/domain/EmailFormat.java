package org.schoolfollowup.common.domain;

import java.util.regex.Pattern;

/** The one email format rule (local@domain.tld) shared by registration and invitations. */
public final class EmailFormat {

    public static final int MAX_LENGTH = 320;
    /** Surrounding whitespace is tolerated because emails are trimmed before use. */
    public static final String REGEX = "^\\s*[^@\\s]+@[^@\\s]+\\.[^@\\s]+\\s*$";
    private static final Pattern PATTERN = Pattern.compile(REGEX);

    private EmailFormat() {}

    public static boolean isValid(String email) {
        return email != null && email.length() <= MAX_LENGTH && PATTERN.matcher(email).matches();
    }
}
