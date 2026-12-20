package org.schoolfollowup.common.infra;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.ConfigDataApplicationContextInitializer;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;

/** With profile prod the app refuses to start on an insecure configuration; other profiles are untouched. */
class ProductionGuardTest {

    private static final String DEV_SECRET = "dev-only-secret-change-me-0123456789abcdef";
    private static final String GOOD_SECRET = "0123456789abcdef0123456789abcdef-prod";

    private final ApplicationContextRunner prod = new ApplicationContextRunner()
        .withInitializer(ctx -> ctx.getEnvironment().setActiveProfiles("prod"))
        .withUserConfiguration(ProductionGuard.class);

    /** A valid prod configuration with the given {@code key=value} entries replaced (or removed with a bare key). */
    private static String[] config(String... overrides) {
        List<String> all = new ArrayList<>(List.of("app.jwt.secret=" + GOOD_SECRET,
            "app.public-url=https://hifz.verathic.com", "app.mail.from=no-reply@hifz.verathic.com",
            "spring.mail.host=smtp.example.com", "spring.mail.username=user", "spring.mail.password=pw",
            "app.metrics.username=prometheus", "app.metrics.password=scrape-pw"));
        for (String o : overrides) {
            String key = o.substring(0, o.indexOf('='));
            all.removeIf(e -> e.startsWith(key + "="));
            all.add(o);
        }
        return all.toArray(String[]::new);
    }

    private void rejects(String message, String... overrides) {
        prod.withPropertyValues(config(overrides)).run(ctx -> assertThat(ctx).hasFailed().getFailure()
            .isInstanceOf(IllegalStateException.class).hasMessageContaining(message));
    }

    @Test
    void blankMetricsCredentialsRejected() {
        rejects("APP_METRICS_USER", "app.metrics.username=");
        rejects("APP_METRICS_PASSWORD", "app.metrics.password=");
    }

    @Test
    void devSecretRejectedInProd() {
        rejects("app.jwt.secret", "app.jwt.secret=" + DEV_SECRET);
    }

    @Test
    void shortSecretRejected() {
        rejects("32", "app.jwt.secret=too-short-secret");
    }

    @Test
    void httpPublicUrlRejected() {
        rejects("app.public-url", "app.public-url=http://hifz.verathic.com");
    }

    @Test
    void blankPublicUrlRejected() {
        rejects("app.public-url", "app.public-url=");
    }

    @Test
    void leadingSpaceAndHostlessUrlsRejected() {
        org.assertj.core.api.Assertions.assertThatThrownBy(() -> ProductionGuard.validate(GOOD_SECRET, " https://x.com"))
            .isInstanceOf(IllegalStateException.class).hasMessageContaining("app.public-url");
        org.assertj.core.api.Assertions.assertThatThrownBy(() -> ProductionGuard.validate(GOOD_SECRET, "https://"))
            .isInstanceOf(IllegalStateException.class).hasMessageContaining("app.public-url");
    }

    @Test
    void blankMailSettingsRejected() {
        rejects("app.mail.from", "app.mail.from=");
        rejects("spring.mail.host", "spring.mail.host=");
        rejects("spring.mail.username", "spring.mail.username=");
        rejects("spring.mail.password", "spring.mail.password=");
    }

    @Test
    void validProdConfigStarts() {
        prod.withPropertyValues(config()).run(ctx -> assertThat(ctx).hasNotFailed());
    }

    @Test
    void defaultProfileIsNotGuarded() {
        new ApplicationContextRunner().withUserConfiguration(ProductionGuard.class)
            .withPropertyValues("app.jwt.secret=" + DEV_SECRET, "app.public-url=http://localhost:8080")
            .run(ctx -> assertThat(ctx).hasNotFailed());
    }

    /** With the real application-prod.yml and no environment, the guard (not a placeholder error) names the variable. */
    @Test
    void missingEnvironmentNamesTheVariable() {
        new ApplicationContextRunner()
            .withInitializer(new ConfigDataApplicationContextInitializer())
            .withInitializer(ctx -> ctx.getEnvironment().setActiveProfiles("prod"))
            .withUserConfiguration(ProductionGuard.class)
            .run(ctx -> assertThat(ctx).hasFailed().getFailure().isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("APP_JWT_SECRET"));
    }
}
