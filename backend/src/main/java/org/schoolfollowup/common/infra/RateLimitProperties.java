package org.schoolfollowup.common.infra;

import java.time.Duration;
import java.util.Map;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

/**
 * In-memory request limits ({@code app.rate-limit.*}). Each named limit allows {@code capacity} requests per
 * {@code period}, refilled gradually. The production values live in application.yml; the test config raises them.
 *
 * @param enabled   off only for local experiments; production keeps it on
 * @param cacheSize most buckets kept at once, so clients rotating IPs or emails cannot grow memory without bound
 * @param limits    by name, see {@link RateLimiter} for the names in use
 */
@ConfigurationProperties("app.rate-limit")
public record RateLimitProperties(@DefaultValue("true") boolean enabled,
                                  @DefaultValue("100000") long cacheSize,
                                  Map<String, Limit> limits) {

    public RateLimitProperties {
        limits = limits == null ? Map.of() : Map.copyOf(limits);
    }

    public record Limit(long capacity, Duration period) {

        public Limit {
            if (capacity < 1 || period == null || period.isZero() || period.isNegative()) {
                throw new IllegalArgumentException("A rate limit needs capacity >= 1 and a positive period");
            }
        }
    }
}
