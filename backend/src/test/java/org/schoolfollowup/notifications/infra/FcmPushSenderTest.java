package org.schoolfollowup.notifications.infra;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.Message;
import com.google.firebase.messaging.MessagingErrorCode;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.schoolfollowup.notifications.domain.DevicePlatform;
import org.schoolfollowup.notifications.domain.DeviceToken;
import org.schoolfollowup.notifications.domain.PushMessage;

class FcmPushSenderTest {

    private static final UUID USER = UUID.randomUUID();
    private static final PushMessage MESSAGE = new PushMessage(USER, "Zaid — حصة تحفيظ", "حاضر",
        Map.of("notificationId", "n-1", "studentId", "s-1"));

    private final FirebaseMessaging firebase = mock(FirebaseMessaging.class);
    private final DeviceTokenRepository tokens = mock(DeviceTokenRepository.class);
    private final FcmPushSender sender = new FcmPushSender(firebase, tokens);

    private void userHasTokens(String... values) {
        List<DeviceToken> list = java.util.Arrays.stream(values).map(FcmPushSenderTest::deviceToken).toList();
        when(tokens.findByUserIdAndPlatformIn(USER, List.of(DevicePlatform.ANDROID, DevicePlatform.WEB)))
            .thenReturn(list);
    }

    private static DeviceToken deviceToken(String value) {
        DeviceToken t = mock(DeviceToken.class);
        when(t.getToken()).thenReturn(value);
        return t;
    }

    private static FirebaseMessagingException failure(MessagingErrorCode code) {
        FirebaseMessagingException e = mock(FirebaseMessagingException.class);
        when(e.getMessagingErrorCode()).thenReturn(code);
        return e;
    }

    @Test
    void sendsOnePerTokenWithDataIds() throws Exception {
        userHasTokens("t1", "t2");
        doReturn("id").when(firebase).send(any(Message.class));

        sender.send(MESSAGE);

        ArgumentCaptor<Message> sent = ArgumentCaptor.forClass(Message.class);
        verify(firebase, org.mockito.Mockito.times(2)).send(sent.capture());
        assertThat(sent.getAllValues()).extracting(m -> field(m, "token")).containsExactlyInAnyOrder("t1", "t2");
        for (Message m : sent.getAllValues()) {
            assertThat(field(m, "data")).isEqualTo(MESSAGE.data());
            Object n = field(m, "notification");
            assertThat(field(n, "title")).isEqualTo(MESSAGE.title());
            assertThat(field(n, "body")).isEqualTo(MESSAGE.body());
        }
    }

    @Test
    void unregisteredTokenDeleted() throws Exception {
        userHasTokens("dead", "alive", "malformed");
        doThrow(failure(MessagingErrorCode.UNREGISTERED)).when(firebase).send(msgWithToken("dead"));
        doThrow(failure(MessagingErrorCode.INVALID_ARGUMENT)).when(firebase).send(msgWithToken("malformed"));
        doReturn("id").when(firebase).send(msgWithToken("alive"));

        sender.send(MESSAGE);

        verify(tokens).deleteByToken("dead");
        verify(tokens).deleteByToken("malformed");
        verify(tokens, never()).deleteByToken("alive");
    }

    @Test
    void otherErrorKeepsToken() throws Exception {
        userHasTokens("t1", "t2");
        doThrow(failure(MessagingErrorCode.UNAVAILABLE)).when(firebase).send(msgWithToken("t1"));
        doReturn("id").when(firebase).send(msgWithToken("t2"));

        sender.send(MESSAGE);

        verify(tokens, never()).deleteByToken(any());
        verify(firebase).send(msgWithToken("t2"));
    }

    private static Message msgWithToken(String token) {
        return org.mockito.ArgumentMatchers.argThat(m -> m != null && token.equals(field(m, "token")));
    }

    private static Object field(Object target, String name) {
        try {
            java.lang.reflect.Field f = target.getClass().getDeclaredField(name);
            f.setAccessible(true);
            return f.get(target);
        } catch (ReflectiveOperationException e) {
            throw new AssertionError(e);
        }
    }
}
