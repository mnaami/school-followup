package org.schoolfollowup.quran.domain;

public class QuranDataException extends RuntimeException {
    public QuranDataException(String message) {
        super(message);
    }

    public QuranDataException(String message, Throwable cause) {
        super(message, cause);
    }
}
