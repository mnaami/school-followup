package org.schoolfollowup.auth.api;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import ch.qos.logback.classic.Level;
import ch.qos.logback.classic.Logger;
import ch.qos.logback.classic.spi.ILoggingEvent;
import ch.qos.logback.classic.spi.ThrowableProxyUtil;
import ch.qos.logback.core.read.ListAppender;
import java.net.http.HttpResponse;
import java.time.Instant;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.support.Api;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.config.YamlPropertiesFactoryBean;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.springframework.core.io.ClassPathResource;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * A unique-email violation (a double-tapped register racing the existence check) must not put the address in the
 * logs: pgjdbc's message carries {@code Detail: Key (email)=(…) already exists} and Hibernate's SqlExceptionHelper
 * logs it at ERROR (category {@code org.hibernate.orm.jdbc.error} in Hibernate 7). The production logging levels
 * are applied here, read from application-prod.yml.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class DuplicateEmailLogIT {

    private static final String SQL_EXCEPTION_HELPER = "org.hibernate.engine.jdbc.spi.SqlExceptionHelper";
    private static final String JDBC_ERROR = "org.hibernate.orm.jdbc.error";
    private static final List<String> SILENCED = List.of(SQL_EXCEPTION_HELPER, JDBC_ERROR);

    @LocalServerPort
    int port;

    @Autowired
    AppUserRepository users;

    @Autowired
    TransactionTemplate tx;

    private final ListAppender<ILoggingEvent> logs = new ListAppender<>();
    private final Logger root = (Logger) LoggerFactory.getLogger(Logger.ROOT_LOGGER_NAME);
    private final Map<Logger, Level> previous = new HashMap<>();

    @BeforeEach
    void attach() {
        previous.put(root, root.getLevel());
        root.setLevel(Level.INFO);
        for (String name : SILENCED) {
            Logger logger = (Logger) LoggerFactory.getLogger(name);
            previous.put(logger, logger.getLevel());
            String prodLevel = productionLevel(name);
            if (prodLevel != null) {
                logger.setLevel(Level.toLevel(prodLevel));
            }
        }
        logs.start();
        root.addAppender(logs);
    }

    @AfterEach
    void detach() {
        root.detachAppender(logs);
        previous.forEach(Logger::setLevel);
    }

    private static String productionLevel(String logger) {
        YamlPropertiesFactoryBean yaml = new YamlPropertiesFactoryBean();
        yaml.setResources(new ClassPathResource("application-prod.yml"));
        return yaml.getObject().getProperty("logging.level." + logger);
    }

    private String everything() {
        StringBuilder sb = new StringBuilder();
        for (ILoggingEvent e : List.copyOf(logs.list)) {
            sb.append(e.getFormattedMessage()).append('\n');
            if (e.getThrowableProxy() != null) {
                sb.append(ThrowableProxyUtil.asString(e.getThrowableProxy())).append('\n');
            }
        }
        return sb.toString();
    }

    @Test
    void productionSilencesHibernateSqlErrorLogging() {
        for (String name : SILENCED) {
            assertThat(productionLevel(name)).as(name).isEqualToIgnoringCase("OFF");
        }
    }

    @Test
    void forcedUniqueViolationLogsNoEmail() {
        String email = "dup-forced-" + UUID.randomUUID() + "@example.com";
        tx.executeWithoutResult(s -> users.saveAndFlush(new AppUser(email, "First", Instant.now())));

        assertThatThrownBy(() -> tx.executeWithoutResult(
            s -> users.saveAndFlush(new AppUser(email, "Second", Instant.now()))))
            .isInstanceOf(DataIntegrityViolationException.class);

        assertThat(everything()).doesNotContain(email);
    }

    @Test
    void concurrentRegistersGetOneAccountCleanConflictsAndNoEmailInLogs() throws Exception {
        String email = "dup-race-" + UUID.randomUUID() + "@example.com";
        String body = "{\"email\":\"" + email + "\",\"password\":\"password123\",\"displayName\":\"Race\"}";
        Api api = new Api(port);
        int n = 8;
        CountDownLatch start = new CountDownLatch(1);
        List<Future<HttpResponse<String>>> futures = new ArrayList<>();
        try (ExecutorService pool = Executors.newFixedThreadPool(n)) {
            for (int i = 0; i < n; i++) {
                Callable<HttpResponse<String>> call = () -> {
                    start.await();
                    return api.post("/api/v1/auth/register", null, body);
                };
                futures.add(pool.submit(call));
            }
            start.countDown();
            List<HttpResponse<String>> responses = new ArrayList<>();
            for (var f : futures) {
                responses.add(f.get());
            }
            assertThat(responses).filteredOn(r -> r.statusCode() == 201).hasSize(1);
            for (var r : responses) {
                if (r.statusCode() != 201) {
                    assertThat(r.statusCode()).isEqualTo(409);
                    assertThat(r.headers().firstValue("Content-Type")).hasValueSatisfying(
                        v -> assertThat(v).startsWith("application/problem+json"));
                    assertThat(r.body()).contains("Email already registered").doesNotContain(email);
                }
            }
        }
        assertThat(everything()).doesNotContain(email);
    }
}
