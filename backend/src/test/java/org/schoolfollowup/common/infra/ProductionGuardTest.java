package org.schoolfollowup.common.infra;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.runner.ApplicationContextRunner;

/** With profile prod the app refuses to start on an insecure configuration; other profiles are untouched. */
class ProductionGuardTest {

    private static final String DEV_SECRET = "dev-only-secret-change-me-0123456789abcdef";
    private static final String GOOD_SECRET = "0123456789abcdef0123456789abcdef-prod";

    private final ApplicationContextRunner prod = new ApplicationContextRunner()
        .withInitializer(ctx -> ctx.getEnvironment().setActiveProfiles("prod"))
        .withUserConfiguration(ProductionGuard.class);

    @Test
    void devSecretRejectedInProd() {
        prod.withPropertyValues("app.jwt.secret=" + DEV_SECRET, "app.public-url=https://hifz.verathic.com")
            .run(ctx -> assertThat(ctx).hasFailed().getFailure()
                .isInstanceOf(IllegalStateException.class).hasMessageContaining("app.jwt.secret"));
    }

    @Test
    void shortSecretRejected() {
        prod.withPropertyValues("app.jwt.secret=too-short-secret", "app.public-url=https://hifz.verathic.com")
            .run(ctx -> assertThat(ctx).hasFailed().getFailure()
                .isInstanceOf(IllegalStateException.class).hasMessageContaining("32"));
    }

    @Test
    void httpPublicUrlRejected() {
        prod.withPropertyValues("app.jwt.secret=" + GOOD_SECRET, "app.public-url=http://hifz.verathic.com")
            .run(ctx -> assertThat(ctx).hasFailed().getFailure()
                .isInstanceOf(IllegalStateException.class).hasMessageContaining("app.public-url"));
    }

    @Test
    void blankPublicUrlRejected() {
        prod.withPropertyValues("app.jwt.secret=" + GOOD_SECRET, "app.public-url=")
            .run(ctx -> assertThat(ctx).hasFailed().getFailure()
                .isInstanceOf(IllegalStateException.class).hasMessageContaining("app.public-url"));
    }

    @Test
    void validProdConfigStarts() {
        prod.withPropertyValues("app.jwt.secret=" + GOOD_SECRET, "app.public-url=https://hifz.verathic.com")
            .run(ctx -> assertThat(ctx).hasNotFailed());
    }

    @Test
    void defaultProfileIsNotGuarded() {
        new ApplicationContextRunner().withUserConfiguration(ProductionGuard.class)
            .withPropertyValues("app.jwt.secret=" + DEV_SECRET, "app.public-url=http://localhost:8080")
            .run(ctx -> assertThat(ctx).hasNotFailed());
    }
}
