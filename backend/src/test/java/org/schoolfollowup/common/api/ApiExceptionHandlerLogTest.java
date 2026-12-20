package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.classic.spi.ThrowableProxyUtil;
import ch.qos.logback.core.read.ListAppender;
import org.junit.jupiter.api.Test;
import org.slf4j.LoggerFactory;
import org.springframework.http.ProblemDetail;

/** The 500 handler logs the exception class and a correlation id, never the message or stack trace. */
class ApiExceptionHandlerLogTest {

    @Test
    void unhandledExceptionLogsClassAndCorrelationIdOnly() {
        Logger logger = (Logger) LoggerFactory.getLogger(ApiExceptionHandler.class);
        ListAppender<ILoggingEvent> logs = new ListAppender<>();
        logs.start();
        logger.addAppender(logs);
        try {
            ProblemDetail p = new ApiExceptionHandler()
                .unexpected(new IllegalStateException("Key (email)=(sentinel@example.com) already exists"));

            String correlationId = String.valueOf(p.getProperties().get("correlationId"));
            assertThat(correlationId).isNotBlank();
            StringBuilder all = new StringBuilder();
            for (ILoggingEvent e : logs.list) {
                all.append(e.getFormattedMessage());
                if (e.getThrowableProxy() != null) {
                    all.append(ThrowableProxyUtil.asString(e.getThrowableProxy()));
                }
            }
            assertThat(all.toString()).contains("Unhandled exception", "java.lang.IllegalStateException", correlationId)
                .doesNotContain("sentinel@example.com", "already exists");
        } finally {
            logger.detachAppender(logs);
        }
    }
}
