package org.schoolfollowup.common.api;

/** Thrown when a resource existed but was deleted; mapped to HTTP 410. */
public class GoneException extends RuntimeException {

    public GoneException(String message) {
        super(message);
    }
}
