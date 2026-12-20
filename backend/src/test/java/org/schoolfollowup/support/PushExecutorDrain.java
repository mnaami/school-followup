package org.schoolfollowup.support;

import static org.awaitility.Awaitility.await;

import java.time.Duration;
import java.util.concurrent.ThreadPoolExecutor;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

/**
 * Notifications and pushes run on bounded executors, off the request thread. A test that has just saved a session
 * (or published an event) calls this to wait until every submitted task has finished. A task submits its follow-up
 * work (the push) before it ends, so executors are checked in pipeline order, twice, to be sure nothing slipped by.
 */
public final class PushExecutorDrain {

    private PushExecutorDrain() {}

    /** Waits until each executor has finished everything submitted to it (tasks submitted == completed). */
    public static void idle(ThreadPoolTaskExecutor... executors) {
        for (int round = 0; round < 2; round++) {
            for (ThreadPoolTaskExecutor e : executors) {
                ThreadPoolExecutor pool = e.getThreadPoolExecutor();
                await().atMost(Duration.ofSeconds(20)).pollInterval(Duration.ofMillis(10))
                    .until(() -> pool.getCompletedTaskCount() == pool.getTaskCount());
            }
        }
    }
}
