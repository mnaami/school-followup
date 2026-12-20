package org.schoolfollowup.common.infra;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Emails per day for each {@link MailBucket} ({@code app.mail.daily-limit.*}). Together they stay under the mail
 * provider's daily quota (Brevo free: 300/day), so a flood of one kind cannot stop the other. Unset: 150 and 100.
 */
@ConfigurationProperties("app.mail.daily-limit")
public record MailBudgetProperties(Integer unauthenticated, Integer staff) {

    public MailBudgetProperties {
        unauthenticated = unauthenticated == null ? 150 : unauthenticated;
        staff = staff == null ? 100 : staff;
        if (unauthenticated < 1 || staff < 1) {
            throw new IllegalArgumentException("A daily mail limit must be at least 1");
        }
    }

    int limit(MailBucket bucket) {
        return switch (bucket) {
            case UNAUTHENTICATED -> unauthenticated;
            case STAFF -> staff;
        };
    }
}
