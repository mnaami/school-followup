package org.schoolfollowup.tenancy.domain;

import org.schoolfollowup.common.infra.AppProperties;
import org.springframework.stereotype.Component;

/** Arabic subject and body of the invitation email; the link carries the token as a path segment. */
@Component
public class InvitationEmails {

    public record Content(String subject, String body) {}

    private final AppProperties props;

    public InvitationEmails(AppProperties props) {
        this.props = props;
    }

    public Content invitation(String institutionName, Role role, String token) {
        String link = props.publicUrl() + "/invitations/" + token;
        String roleLabel = role == Role.ADMIN ? "مشرف" : "معلم";
        return new Content("دعوة للانضمام إلى " + institutionName,
            "السلام عليكم،\n\n"
                + "تمت دعوتك للانضمام إلى «" + institutionName + "» بصفة " + roleLabel + ".\n"
                + "لقبول الدعوة، افتح الرابط التالي (صالح لمدة 7 أيام):\n"
                + link + "\n\n"
                + "إذا لم تكن تتوقع هذه الدعوة، يمكنك تجاهل هذه الرسالة.");
    }
}
