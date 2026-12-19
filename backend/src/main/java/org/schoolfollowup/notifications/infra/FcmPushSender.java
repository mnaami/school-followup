package org.schoolfollowup.notifications.infra;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.MessagingErrorCode;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.util.List;
import org.schoolfollowup.notifications.domain.DevicePlatform;
import org.schoolfollowup.notifications.domain.DeviceToken;
import org.schoolfollowup.notifications.domain.PushMessage;
import org.schoolfollowup.notifications.domain.PushSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Sends through Firebase Cloud Messaging, one message per Android or web token of the user. A token FCM no longer
 * knows (UNREGISTERED) or rejects (INVALID_ARGUMENT) is deleted; any other error keeps the token. Logs carry ids
 * and error codes only.
 */
public class FcmPushSender implements PushSender {

    private static final Logger log = LoggerFactory.getLogger(FcmPushSender.class);

    private static final List<DevicePlatform> PLATFORMS = List.of(DevicePlatform.ANDROID, DevicePlatform.WEB);

    private final FirebaseMessaging firebase;
    private final DeviceTokenRepository tokens;

    /** From a service-account JSON file. */
    public static FcmPushSender fromCredentialsFile(String path, DeviceTokenRepository tokens) {
        try (InputStream in = new FileInputStream(path)) {
            FirebaseOptions options = FirebaseOptions.builder().setCredentials(GoogleCredentials.fromStream(in)).build();
            FirebaseApp app = FirebaseApp.getApps().stream().filter(a -> a.getName().equals("school-followup"))
                .findFirst().orElseGet(() -> FirebaseApp.initializeApp(options, "school-followup"));
            return new FcmPushSender(FirebaseMessaging.getInstance(app), tokens);
        } catch (IOException e) {
            throw new UncheckedIOException("Cannot read the FCM credentials file", e);
        }
    }

    FcmPushSender(FirebaseMessaging firebase, DeviceTokenRepository tokens) {
        this.firebase = firebase;
        this.tokens = tokens;
    }

    @Override
    public void send(PushMessage message) {
        for (DeviceToken device : tokens.findByUserIdAndPlatformIn(message.userId(), PLATFORMS)) {
            String token = device.getToken();
            Message fcm = Message.builder()
                .setToken(token)
                .setNotification(com.google.firebase.messaging.Notification.builder()
                    .setTitle(message.title()).setBody(message.body()).build())
                .putAllData(message.data())
                .build();
            try {
                firebase.send(fcm);
            } catch (FirebaseMessagingException e) {
                MessagingErrorCode code = e.getMessagingErrorCode();
                if (code == MessagingErrorCode.UNREGISTERED || code == MessagingErrorCode.INVALID_ARGUMENT) {
                    tokens.deleteByToken(token);
                    log.info("Dropped a push token of user {} ({})", message.userId(), code);
                } else {
                    log.warn("Push to a device of user {} failed ({})", message.userId(), code);
                }
            } catch (RuntimeException e) {
                log.warn("Push to a device of user {} failed ({})", message.userId(), e.getClass().getSimpleName());
            }
        }
    }
}
