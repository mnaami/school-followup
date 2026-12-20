package org.schoolfollowup.common.infra;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Properties;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.config.YamlPropertiesFactoryBean;
import org.springframework.core.io.ClassPathResource;

/**
 * The limits shipped in application.yml (the ITs raise them; RateLimitIT repeats these values). Registration must
 * let a whole class sign up from one mosque Wi-Fi or carrier-grade NAT address: email/password is the only path.
 */
class RateLimitDefaultsTest {

    private static Properties shipped() {
        YamlPropertiesFactoryBean yaml = new YamlPropertiesFactoryBean();
        yaml.setResources(new ClassPathResource("application.yml"));
        return yaml.getObject();
    }

    @Test
    void registerAllowsThirtyAnHourPerNetwork() {
        Properties p = shipped();
        assertThat(p.getProperty("app.rate-limit.limits.register.capacity")).isEqualTo("30");
        assertThat(p.getProperty("app.rate-limit.limits.register.period")).isEqualTo("1h");
    }
}
