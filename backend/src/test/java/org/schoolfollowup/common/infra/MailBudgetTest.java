package org.schoolfollowup.common.infra;

import static org.assertj.core.api.Assertions.assertThat;

import ch.qos.logback.classic.Level;
import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.core.read.ListAppender;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.slf4j.LoggerFactory;

/** A daily ceiling per kind of mail, so a flood of sign-ups cannot use up the provider's daily quota. */
class MailBudgetTest {

    private final SimpleMeterRegistry meters = new SimpleMeterRegistry();
    private final ListAppender<ILoggingEvent> logs = new ListAppender<>();
    private final Logger logger = (Logger) LoggerFactory.getLogger(MailDispatcher.class);

    @BeforeEach
    void attach() {
        logs.start();
        logger.addAppender(logs);
    }

    @AfterEach
    void detach() {
        logger.detachAppender(logs);
    }

    private double dropped(String bucket) {
        var counter = meters.find("mail.dropped").tag("bucket", bucket).counter();
        return counter == null ? 0 : counter.count();
    }

    @Test
    void defaultsAre150UnauthenticatedAnd100Staff() {
        var defaults = new MailBudgetProperties(null, null);
        assertThat(defaults.unauthenticated()).isEqualTo(150);
        assertThat(defaults.staff()).isEqualTo(100);
    }

    @Test
    void eachBucketHasItsOwnDailyCeiling() {
        MailBudget budget = new MailBudget(new MailBudgetProperties(3, 2), meters);
        for (int i = 0; i < 3; i++) {
            assertThat(budget.tryAcquire(MailBucket.UNAUTHENTICATED)).isTrue();
        }
        assertThat(budget.tryAcquire(MailBucket.UNAUTHENTICATED)).isFalse();
        // Staff mail is unaffected by a drained sign-up bucket.
        assertThat(budget.tryAcquire(MailBucket.STAFF)).isTrue();
        assertThat(budget.tryAcquire(MailBucket.STAFF)).isTrue();
        assertThat(budget.tryAcquire(MailBucket.STAFF)).isFalse();
    }

    @Test
    void dispatcherDropsMailOverBudgetCountsAndLogsOnlyTheBucket() throws Exception {
        List<String> sent = new CopyOnWriteArrayList<>();
        Mailer mailer = (to, subject, body) -> sent.add(to);
        MailBudget budget = new MailBudget(new MailBudgetProperties(1, 1), meters);
        MailDispatcher dispatcher = new MailDispatcher(mailer, budget);
        String first = "first@example.com";
        String second = "second-victim@example.com";

        dispatcher.sendAfterCommit(MailBucket.UNAUTHENTICATED, first, "s", "b");
        dispatcher.sendAfterCommit(MailBucket.UNAUTHENTICATED, second, "s", "b");
        dispatcher.sendAfterCommit(MailBucket.STAFF, "staff@example.com", "s", "b");
        dispatcher.shutdown();
        dispatcher.awaitTermination(5, TimeUnit.SECONDS);

        assertThat(sent).containsExactlyInAnyOrder(first, "staff@example.com");
        assertThat(dropped("unauthenticated")).isEqualTo(1.0);
        assertThat(dropped("staff")).isZero();
        var warnings = logs.list.stream().filter(e -> e.getLevel() == Level.WARN).toList();
        assertThat(warnings).hasSize(1);
        assertThat(warnings.getFirst().getFormattedMessage()).contains("unauthenticated").doesNotContain(second);
    }
}
