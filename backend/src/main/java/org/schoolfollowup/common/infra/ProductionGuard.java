package org.schoolfollowup.common.infra;

import java.nio.charset.StandardCharsets;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.config.BeanFactoryPostProcessor;
import org.springframework.beans.factory.config.ConfigurableListableBeanFactory;
import org.springframework.context.EnvironmentAware;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

/**
 * Refuses to start under profile {@code prod} with a dev JWT secret, a short one, or a non-https public URL.
 * A {@link BeanFactoryPostProcessor} so it fails before the datasource, Liquibase or any other bean is created.
 */
@Profile("prod")
@Component
public class ProductionGuard implements BeanFactoryPostProcessor, EnvironmentAware {

    static final String DEV_JWT_SECRET = "dev-only-secret-change-me-0123456789abcdef";

    private Environment environment;

    @Override
    public void setEnvironment(Environment environment) {
        this.environment = environment;
    }

    @Override
    public void postProcessBeanFactory(ConfigurableListableBeanFactory beanFactory) throws BeansException {
        validate(environment.getProperty("app.jwt.secret", ""), environment.getProperty("app.public-url", ""));
    }

    static void validate(String jwtSecret, String publicUrl) {
        if (jwtSecret.isBlank() || DEV_JWT_SECRET.equals(jwtSecret)) {
            throw new IllegalStateException(
                "Refusing to start in prod: app.jwt.secret (APP_JWT_SECRET) is unset or the dev default");
        }
        if (jwtSecret.getBytes(StandardCharsets.UTF_8).length < 32) {
            throw new IllegalStateException(
                "Refusing to start in prod: app.jwt.secret (APP_JWT_SECRET) must be at least 32 bytes");
        }
        if (!publicUrl.strip().toLowerCase().startsWith("https://")) {
            throw new IllegalStateException(
                "Refusing to start in prod: app.public-url (APP_PUBLIC_URL) must be set and start with https://");
        }
    }
}
