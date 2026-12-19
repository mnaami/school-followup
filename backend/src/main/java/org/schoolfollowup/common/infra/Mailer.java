package org.schoolfollowup.common.infra;

/** Sends a plain-text email. Implementations must not leak failures to callers' business flow. */
public interface Mailer {

    void send(String to, String subject, String textBody);
}
