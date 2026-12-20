package org.schoolfollowup.common.infra;

import com.github.benmanes.caffeine.cache.Cache;
import com.github.benmanes.caffeine.cache.Caffeine;
import io.github.bucket4j.Bandwidth;
import io.github.bucket4j.Bucket;
import io.github.bucket4j.ConsumptionProbe;
import java.time.Duration;
import java.util.concurrent.TimeUnit;
import org.schoolfollowup.common.api.TooManyRequestsException;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * Token buckets kept in memory (one instance, see the deployment) in a size-bounded cache: when it is full the
 * least recently used buckets are dropped, which can only make a limit more lenient, never block anyone wrongly.
 */
@Component
@EnableConfigurationProperties(RateLimitProperties.class)
public class RateLimiter {

    public static final String REGISTER = "register";
    public static final String LOGIN = "login";
    public static final String FORGOT_IP = "forgot-ip";
    public static final String FORGOT_EMAIL = "forgot-email";
    public static final String VERIFY_REQUEST = "verify-request";
    /** Shared by staff invitations and parent links: both send an invitation email. */
    public static final String INVITATIONS = "invitations";

    private final RateLimitProperties properties;
    private final Cache<String, Bucket> buckets;

    public RateLimiter(RateLimitProperties properties) {
        this.properties = properties;
        Duration longest = properties.limits().values().stream()
            .map(RateLimitProperties.Limit::period).max(Duration::compareTo).orElse(Duration.ofHours(1));
        // An idle bucket is full again after its period, so dropping it then changes nothing.
        this.buckets = Caffeine.newBuilder()
            .maximumSize(properties.cacheSize())
            .expireAfterAccess(longest)
            .build();
    }

    /**
     * Spends one request from the named limit for this key.
     *
     * @throws TooManyRequestsException when the bucket is empty, with the seconds until a request is allowed again
     */
    public void check(String limitName, String key) {
        if (!properties.enabled()) {
            return;
        }
        RateLimitProperties.Limit limit = properties.limits().get(limitName);
        if (limit == null) {
            throw new IllegalStateException("No rate limit configured for " + limitName);
        }
        Bucket bucket = buckets.get(limitName + '\u0000' + key, k -> newBucket(limit));
        ConsumptionProbe probe = bucket.tryConsumeAndReturnRemaining(1);
        if (!probe.isConsumed()) {
            long seconds = Math.max(1, TimeUnit.NANOSECONDS.toSeconds(probe.getNanosToWaitForRefill() + 999_999_999L));
            throw new TooManyRequestsException(seconds);
        }
    }

    private static Bucket newBucket(RateLimitProperties.Limit limit) {
        return Bucket.builder()
            .addLimit(Bandwidth.builder().capacity(limit.capacity())
                .refillGreedy(limit.capacity(), limit.period()).build())
            .build();
    }
}
