package org.schoolfollowup.common.infra;

import jakarta.annotation.PreDestroy;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.RejectedExecutionException;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

/**
 * Sends mail after the surrounding transaction commits (never for a rolled-back one) and off the request thread,
 * so SMTP latency neither blocks the request nor reveals whether an address exists. Each mail is spent from a
 * daily {@link MailBudget}; over budget it is dropped (logged with the bucket name only).
 */
@Component
public class MailDispatcher {

    private static final Logger log = LoggerFactory.getLogger(MailDispatcher.class);

    private final Mailer mailer;
    private final MailBudget budget;
    private final ThreadPoolExecutor executor = new ThreadPoolExecutor(
        1, 2, 30, TimeUnit.SECONDS, new ArrayBlockingQueue<>(200), r -> {
            Thread t = new Thread(r, "mail-sender");
            t.setDaemon(true);
            return t;
        });

    public MailDispatcher(Mailer mailer, MailBudget budget) {
        this.mailer = mailer;
        this.budget = budget;
    }

    public void sendAfterCommit(MailBucket bucket, String to, String subject, String body) {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    enqueue(bucket, to, subject, body);
                }
            });
        } else {
            enqueue(bucket, to, subject, body);
        }
    }

    private void enqueue(MailBucket bucket, String to, String subject, String body) {
        if (!budget.tryAcquire(bucket)) {
            log.warn("Daily mail budget '{}' used up; email dropped", bucket.tag());
            return;
        }
        try {
            executor.execute(() -> {
                try {
                    mailer.send(to, subject, body);
                } catch (RuntimeException e) {
                    log.warn("Failed to send email ({})", e.getClass().getSimpleName());
                }
            });
        } catch (RejectedExecutionException e) {
            log.warn("Mail queue full; email dropped");
        }
    }

    @PreDestroy
    void shutdown() {
        executor.shutdown();
    }

    /** For tests: waits for queued mail after {@link #shutdown()}. */
    boolean awaitTermination(long timeout, TimeUnit unit) throws InterruptedException {
        return executor.awaitTermination(timeout, unit);
    }
}
