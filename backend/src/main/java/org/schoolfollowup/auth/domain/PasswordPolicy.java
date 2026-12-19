package org.schoolfollowup.auth.domain;

import java.nio.charset.StandardCharsets;
import org.schoolfollowup.common.api.BadRequestException;

/** The one password rule: at least 8 characters, at most 72 UTF-8 bytes (BCrypt's limit). */
public final class PasswordPolicy {

    public static final int MAX_BYTES = 72;
    private static final int MIN_LENGTH = 8;

    private PasswordPolicy() {}

    public static void check(String password) {
        if (password.length() < MIN_LENGTH) {
            throw new BadRequestException("Password must be at least 8 characters");
        }
        if (tooLong(password)) {
            throw new BadRequestException("Password is too long");
        }
    }

    public static boolean tooLong(String password) {
        return password.getBytes(StandardCharsets.UTF_8).length > MAX_BYTES;
    }
}
