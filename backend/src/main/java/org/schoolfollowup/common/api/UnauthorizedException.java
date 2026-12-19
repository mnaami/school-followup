package org.schoolfollowup.common.api;

/** Authentication failed or the credential is no longer valid (maps to 401). */
public class UnauthorizedException extends RuntimeException {

    public UnauthorizedException(String message) {
        super(message);
    }
}
