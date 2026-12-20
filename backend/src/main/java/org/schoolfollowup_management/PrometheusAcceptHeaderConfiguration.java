package org.schoolfollowup_management;

import org.schoolfollowup.common.api.PrometheusAcceptHeaderFilter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.actuate.autoconfigure.web.ManagementContextConfiguration;
import org.springframework.boot.actuate.autoconfigure.web.ManagementContextType;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.core.Ordered;

/**
 * Registers {@link PrometheusAcceptHeaderFilter} in the management child context (management.server.port), whose
 * servlet container does not see filters from the main context. Loaded through
 * META-INF/spring/org.springframework.boot.actuate.autoconfigure.web.ManagementContextConfiguration.imports.
 *
 * <p>Lives outside the {@code org.schoolfollowup} package on purpose: component scanning must not pick it up, or
 * the filter would also be registered on the main API port.
 */
@ManagementContextConfiguration(value = ManagementContextType.CHILD, proxyBeanMethods = false)
public class PrometheusAcceptHeaderConfiguration {

    @Bean
    FilterRegistrationBean<PrometheusAcceptHeaderFilter> prometheusAcceptHeaderFilter(
        @Value("${management.endpoints.web.base-path:/actuator}") String basePath,
        @Value("${management.endpoints.web.path-mapping.prometheus:prometheus}") String endpointPath) {
        var registration = new FilterRegistrationBean<>(new PrometheusAcceptHeaderFilter());
        registration.addUrlPatterns(join(basePath, endpointPath));
        // Ahead of Spring Security; it only rewrites Accept, so authentication is unaffected.
        registration.setOrder(Ordered.HIGHEST_PRECEDENCE);
        return registration;
    }

    private static String join(String basePath, String endpointPath) {
        String base = basePath.endsWith("/") ? basePath.substring(0, basePath.length() - 1) : basePath;
        String path = endpointPath.startsWith("/") ? endpointPath : "/" + endpointPath;
        return base + path;
    }
}
