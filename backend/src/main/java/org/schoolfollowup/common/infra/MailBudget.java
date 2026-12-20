package org.schoolfollowup.common.infra;

import io.github.bucket4j.Bandwidth;
import io.github.bucket4j.Bucket;
import io.micrometer.core.instrument.MeterRegistry;
import java.time.Duration;
import java.util.EnumMap;
import java.util.Map;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * Global daily ceilings on outgoing mail, one per {@link MailBucket}, in memory (one instance, see the deployment).
 * Each bucket is refilled in full once a day after its first use, never gradually, so no day can send more than its
 * limit plus what was left of the previous one. A restart refills them: acceptable for a quota guard.
 */
@Component
@EnableConfigurationProperties(MailBudgetProperties.class)
public class MailBudget {

    private final Map<MailBucket, Bucket> buckets = new EnumMap<>(MailBucket.class);
    private final MeterRegistry meters;

    public MailBudget(MailBudgetProperties properties, MeterRegistry meters) {
        this.meters = meters;
        for (MailBucket bucket : MailBucket.values()) {
            int limit = properties.limit(bucket);
            buckets.put(bucket, Bucket.builder()
                .addLimit(Bandwidth.builder().capacity(limit).refillIntervally(limit, Duration.ofDays(1)).build())
                .build());
        }
    }

    /** Spends one email from the bucket; false (and {@code mail.dropped} counted) when the day's budget is gone. */
    public boolean tryAcquire(MailBucket bucket) {
        if (buckets.get(bucket).tryConsume(1)) {
            return true;
        }
        meters.counter("mail.dropped", "bucket", bucket.tag()).increment();
        return false;
    }
}
