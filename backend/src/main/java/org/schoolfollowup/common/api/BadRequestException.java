package org.schoolfollowup.common.api;

/** Thrown when a client request is invalid; mapped to HTTP 400 with the message as detail. */
public class BadRequestException extends RuntimeException {

    public BadRequestException(String message) {
        super(message);
    }
}
