package org.schoolfollowup.parents.domain;

import java.util.List;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.i18n.Messages;
import org.schoolfollowup.common.infra.AppProperties;
import org.springframework.stereotype.Component;

/**
 * Subject and body of the parent emails in the recipient's language. They name the institution and the students'
 * first names only: never notes or any other student data.
 */
@Component
public class ParentEmails {

    public record Content(String subject, String body) {}

    private final AppProperties props;

    public ParentEmails(AppProperties props) {
        this.props = props;
    }

    /** Invitation for an email without a verified account; the link carries the token as a path segment. */
    public Content invitation(AppLanguage language, String institutionName, List<String> studentFirstNames,
                              String token) {
        return new Content(Messages.get(language, "email.parentInvitation.subject", institutionName),
            Messages.get(language, "email.parentInvitation.body", institutionName,
                String.join(Messages.get(language, "list.separator"), studentFirstNames),
                props.publicUrl() + "/invitations/" + token));
    }

    /** Notice to a verified account that was linked to a student right away. */
    public Content linked(AppLanguage language, String institutionName, String studentFirstName) {
        return new Content(Messages.get(language, "email.parentLinked.subject", institutionName),
            Messages.get(language, "email.parentLinked.body", institutionName, studentFirstName));
    }
}
