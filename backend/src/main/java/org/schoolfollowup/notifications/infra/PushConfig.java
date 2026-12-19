package org.schoolfollowup.notifications.infra;

import java.util.concurrent.RejectedExecutionHandler;
import org.schoolfollowup.notifications.domain.PushSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnMissingBean;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableAsync;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

/**
 * Notifications and pushes run off the request thread on one small bounded executor. When it is full the work is
 * dropped and logged (never run on the caller: the session save must not slow down). FCM is on only when
 * {@code app.push.fcm.credentials-file} names a service-account file; otherwise pushes are only logged.
 */
@Configuration
@EnableAsync
public class PushConfig {

    private static final Logger log = LoggerFactory.getLogger(PushConfig.class);

    @Bean("pushExecutor")
    ThreadPoolTaskExecutor pushExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setThreadNamePrefix("push-");
        executor.setCorePoolSize(2);
        executor.setMaxPoolSize(2);
        executor.setQueueCapacity(500);
        executor.setRejectedExecutionHandler(dropAndLog());
        executor.setWaitForTasksToCompleteOnShutdown(true);
        executor.setAwaitTerminationSeconds(10);
        return executor;
    }

    /** Nothing from the task is logged: it could carry a child's name. */
    static RejectedExecutionHandler dropAndLog() {
        return (task, pool) -> log.warn("Push queue full ({} waiting); work dropped", pool.getQueue().size());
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
