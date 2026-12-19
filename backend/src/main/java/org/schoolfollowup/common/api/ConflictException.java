package org.schoolfollowup.common.api;

/** The request conflicts with current state (maps to 409). */
public class ConflictException extends RuntimeException {

    public ConflictException(String message) {
        super(message);
    }
}
