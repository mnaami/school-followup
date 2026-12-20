package org.schoolfollowup.parents.domain;

import java.util.List;
import org.schoolfollowup.common.infra.AppProperties;
import org.springframework.stereotype.Component;

/**
 * Arabic subject and body of the parent emails. They name the institution and the students' first names only:
 * never notes or any other student data.
 */
@Component
public class ParentEmails {

    public record Content(String subject, String body) {}

    private final AppProperties props;

    public ParentEmails(AppProperties props) {
        this.props = props;
    }

    /** Invitation for an email without a verified account; the link carries the token as a path segment. */
    public Content invitation(String institutionName, List<String> studentFirstNames, String token) {
        String link = props.publicUrl() + "/invitations/" + token;
        return new Content("متابعة أبنائك في " + institutionName,
            "السلام عليكم،\n\n"
                + "دعتك «" + institutionName + "» لمتابعة حفظ: " + String.join("، ", studentFirstNames) + ".\n"
                + "لقبول الدعوة، افتح الرابط التالي (صالح لمدة 7 أيام):\n"
                + link + "\n\n"
                + "إذا لم تكن تتوقع هذه الدعوة، يمكنك تجاهل هذه الرسالة.");
    }

    /** Notice to a verified account that was linked to a student right away. */
    public Content linked(String institutionName, String studentFirstName) {
        return new Content("تمت إضافتك وليَّ أمر في " + institutionName,
            "السلام عليكم،\n\n"
                + "أضافتك «" + institutionName + "» وليَّ أمر لـ" + studentFirstName + ".\n"
                + "يمكنك الآن المتابعة من قسم «أبنائي» في التطبيق.\n\n"
                + "إذا لم تكن تتوقع هذه الرسالة، يُرجى التواصل مع المؤسسة.");
    }
}
