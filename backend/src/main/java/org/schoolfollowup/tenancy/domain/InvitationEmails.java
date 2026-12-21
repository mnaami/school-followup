package org.schoolfollowup.tenancy.domain;

import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.i18n.Messages;
import org.schoolfollowup.common.infra.AppProperties;
import org.springframework.stereotype.Component;

/** Subject and body of the invitation email in the recipient's language; the link carries the token as a path segment. */
@Component
public class InvitationEmails {

    public record Content(String subject, String body) {}

    private final AppProperties props;

    public InvitationEmails(AppProperties props) {
        this.props = props;
    }

    public Content invitation(AppLanguage language, String institutionName, Role role, String token) {
        return new Content(Messages.get(language, "email.invitation.subject", institutionName),
            Messages.get(language, "email.invitation.body", institutionName,
                Messages.get(language, "email.role." + role.name()), props.publicUrl() + "/invitations/" + token));
    }
}
