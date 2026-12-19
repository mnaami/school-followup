package org.schoolfollowup.notifications.infra;

import org.schoolfollowup.notifications.domain.PushSender;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

/**
 * Two small bounded executors, so slow pushes can never starve the creation of in-app notifications:
 * {@code notificationExecutor} (creating rows after a session save, queue 2000) and {@code pushExecutor} (sending,
 * queue 500). Neither ever runs work on the caller; a full queue throws, and the submitter logs ids and drops the
 * work. Both are opt-in by name ({@code defaultCandidate = false}), so no unqualified injection lands on them.
 * FCM is on only when {@code app.push.fcm.credentials-file} names a service-account file; otherwise pushes are
 * only logged.
 */
@Configuration
public class PushConfig {

    @Bean(name = "notificationExecutor", defaultCandidate = false)
    ThreadPoolTaskExecutor notificationExecutor() {
        return executor("notif-", 2000);
    }

    @Bean(name = "pushExecutor", defaultCandidate = false)
    ThreadPoolTaskExecutor pushExecutor() {
        return executor("push-", 500);
    }

    private static ThreadPoolTaskExecutor executor(String prefix, int queue) {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setThreadNamePrefix(prefix);
        executor.setCorePoolSize(2);
        executor.setMaxPoolSize(2);
        executor.setQueueCapacity(queue);
        // Default AbortPolicy: a full queue throws TaskRejectedException at the submitter, which logs the ids.
        executor.setWaitForTasksToCompleteOnShutdown(true);
        executor.setAwaitTerminationSeconds(10);
        return executor;
    }

    @Bean
    // An empty value (the default in application.yml) counts as unset, which ConditionalOnProperty would not.
    @ConditionalOnExpression("!'${app.push.fcm.credentials-file:}'.isBlank()")
    PushSender fcmPushSender(@Value("${app.push.fcm.credentials-file}") String credentialsFile,
                             DeviceTokenRepository tokens) {
        return FcmPushSender.fromCredentialsFile(credentialsFile, tokens);
    }

    @Bean
    @ConditionalOnMissingBean(PushSender.class)
    PushSender logPushSender() {
        return new LogPushSender();
    }
}
