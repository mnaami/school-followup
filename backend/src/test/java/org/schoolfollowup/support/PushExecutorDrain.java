package org.schoolfollowup.support;

import static org.awaitility.Awaitility.await;

import java.time.Duration;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

/**
 * Notifications and pushes run on the bounded push executor, off the request thread. A test that has just saved a
 * session (or published an event) calls this to wait until nothing is queued or running. Work submitted by a task
 * (the push after the notification rows) is submitted before that task ends, so an idle executor means all done.
 */
public final class PushExecutorDrain {

    private PushExecutorDrain() {}

    public static void idle(ThreadPoolTaskExecutor executor) {
        await().atMost(Duration.ofSeconds(20)).pollInterval(Duration.ofMillis(10)).until(() ->
            executor.getActiveCount() == 0 && executor.getThreadPoolExecutor().getQueue().isEmpty());
    }
}
