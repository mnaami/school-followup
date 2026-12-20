package org.schoolfollowup.notifications.infra;

import org.schoolfollowup.notifications.domain.PushMessage;
import org.schoolfollowup.notifications.domain.PushSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/** The default sender: says a push would go out, with ids only (never the text, which names a child). */
public class LogPushSender implements PushSender {

    private static final Logger log = LoggerFactory.getLogger(LogPushSender.class);

    @Override
    public void send(PushMessage message) {
        log.info("Push (not sent, FCM is off) for user {} notification {}", message.userId(),
            message.data().get("notificationId"));
    }
}
