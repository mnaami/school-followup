package org.schoolfollowup.notifications.domain;

/**
 * Delivers one push to all of a user's devices. Called off the request thread, after the notification rows have
 * committed. Implementations must not throw for an undeliverable device; the dispatcher also catches anything else.
 */
public interface PushSender {

    void send(PushMessage message);
}
