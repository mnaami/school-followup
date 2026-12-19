package org.schoolfollowup.auth.domain;

import org.schoolfollowup.common.infra.AppProperties;
import org.springframework.stereotype.Component;

/** Arabic subject and body of the account emails, with the link built from {@code app.public-url}. */
@Component
public class AccountEmails {

    public record Content(String subject, String body) {}

    private final AppProperties props;

    public AccountEmails(AppProperties props) {
        this.props = props;
    }

    public Content verification(String displayName, String token) {
        String link = props.publicUrl() + "/verify-email?token=" + token;
        return new Content("تأكيد بريدك الإلكتروني",
            "السلام عليكم " + displayName + "،\n\n"
                + "لتأكيد بريدك الإلكتروني، افتح الرابط التالي (صالح لمدة 48 ساعة):\n"
                + link + "\n\n"
                + "إذا لم تنشئ حسابًا، يمكنك تجاهل هذه الرسالة.");
    }

    public Content passwordReset(String displayName, String token) {
        String link = props.publicUrl() + "/reset-password?token=" + token;
        return new Content("إعادة تعيين كلمة المرور",
            "السلام عليكم " + displayName + "،\n\n"
                + "لإعادة تعيين كلمة المرور، افتح الرابط التالي (صالح لمدة ساعة واحدة):\n"
                + link + "\n\n"
                + "إذا لم تطلب ذلك، يمكنك تجاهل هذه الرسالة.");
    }
}
