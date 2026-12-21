package org.schoolfollowup.auth.domain;

import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.i18n.Messages;
import org.schoolfollowup.common.infra.AppProperties;
import org.springframework.stereotype.Component;

/**
 * Subject and body of the account emails in the recipient's language, with the link built from
 * {@code app.public-url}. No user-supplied text goes in: anyone can trigger these mails to any address.
 */
@Component
public class AccountEmails {

    public record Content(String subject, String body) {}

    private final AppProperties props;

    public AccountEmails(AppProperties props) {
        this.props = props;
    }

    public Content verification(AppLanguage language, String token) {
        return content(language, "email.verification", props.publicUrl() + "/verify-email?token=" + token);
    }

    public Content passwordReset(AppLanguage language, String token) {
        return content(language, "email.passwordReset", props.publicUrl() + "/reset-password?token=" + token);
    }

    private static Content content(AppLanguage language, String key, String link) {
        return new Content(Messages.get(language, key + ".subject"), Messages.get(language, key + ".body", link));
    }
}
