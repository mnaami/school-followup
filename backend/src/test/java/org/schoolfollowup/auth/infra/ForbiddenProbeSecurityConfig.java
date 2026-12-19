package org.schoolfollowup.auth.infra;

import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Bean;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;

/** Test-only: adds a filter-level deny rule so a 403 is produced inside the real security chain. */
@Configuration(proxyBeanMethods = false)
class ForbiddenProbeSecurityConfig {

    @Bean
    Customizer<HttpSecurity> forbiddenProbeRule() {
        return http -> http.authorizeHttpRequests(a -> a.requestMatchers("/test-errors/forbidden").denyAll());
    }
}
