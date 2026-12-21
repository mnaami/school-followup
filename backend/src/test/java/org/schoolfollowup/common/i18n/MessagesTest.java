package org.schoolfollowup.common.i18n;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import java.util.Properties;
import java.util.TreeSet;
import java.util.regex.MatchResult;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.auth.domain.AccountEmails;
import org.schoolfollowup.common.infra.AppProperties;
import org.schoolfollowup.parents.domain.ParentEmails;
import org.schoolfollowup.sessions.domain.DefaultRatingScale;
import org.schoolfollowup.tenancy.domain.InvitationEmails;
import org.schoolfollowup.tenancy.domain.Role;

class MessagesTest {

    private static final AppProperties PROPS = new AppProperties("https://x.test");

    @Test
    void everyLanguageHasTheSameKeysAndPlaceholders() {
        Properties ar = Messages.texts(AppLanguage.AR);
        for (AppLanguage l : AppLanguage.values()) {
            Properties other = Messages.texts(l);
            assertThat(other.stringPropertyNames()).as(l.code()).isEqualTo(ar.stringPropertyNames());
            for (String key : ar.stringPropertyNames()) {
                assertThat(placeholders(other.getProperty(key))).as(l.code() + " " + key)
                    .isEqualTo(placeholders(ar.getProperty(key)));
                assertThat(other.getProperty(key)).as(l.code() + " " + key).isNotBlank();
            }
        }
    }

    @Test
    void noArabicInOtherLanguages() {
        Messages.texts(AppLanguage.EN).forEach((k, v) -> assertThat((String) v).as((String) k)
            .doesNotContainPattern("[\\u0600-\\u06FF]"));
    }

    @Test
    void argumentsAreNeverExpanded() {
        assertThat(Messages.get(AppLanguage.EN, "notification.session.title", "{1} $1 \\", "Sira"))
            .isEqualTo("{1} $1 \\ — Sira session");
    }

    @Test
    void anythingButASupportedCodeIsArabic() {
        assertThat(AppLanguage.of("en")).isEqualTo(AppLanguage.EN);
        for (String code : new String[] {null, "", " ", "fr", "EN", "en-US", "ar"}) {
            assertThat(AppLanguage.of(code)).as(code).isEqualTo(AppLanguage.AR);
        }
        assertThat(RequestLanguage.current()).isEqualTo(AppLanguage.AR);
    }

    @Test
    void onlyUnchangedDefaultRatingsAreTranslated() {
        assertThat(List.of("ممتاز", "جيد", "متوسط", "ضعيف", "لم يحفظ").stream()
            .map(l -> DefaultRatingScale.displayLabel(l, AppLanguage.EN)))
            .containsExactly("Excellent", "Good", "Average", "Weak", "Not memorized");
        assertThat(DefaultRatingScale.displayLabel("ممتاز جدا", AppLanguage.EN)).isEqualTo("ممتاز جدا");
        assertThat(DefaultRatingScale.displayLabel("ممتاز", AppLanguage.AR)).isEqualTo("ممتاز");
    }

    /** The Arabic mails exactly as they read before other languages existed. */
    @Test
    void arabicEmailsAreUnchanged() {
        var verify = new AccountEmails(PROPS).verification(AppLanguage.AR, "t");
        assertThat(verify.subject()).isEqualTo("تأكيد بريدك الإلكتروني");
        assertThat(verify.body()).isEqualTo("السلام عليكم،\n\n"
            + "لتأكيد بريدك الإلكتروني، افتح الرابط التالي (صالح لمدة 48 ساعة):\n"
            + "https://x.test/verify-email?token=t\n\n"
            + "إذا لم تنشئ حسابًا، يمكنك تجاهل هذه الرسالة.");
        var reset = new AccountEmails(PROPS).passwordReset(AppLanguage.AR, "t");
        assertThat(reset.subject()).isEqualTo("إعادة تعيين كلمة المرور");
        assertThat(reset.body()).isEqualTo("السلام عليكم،\n\n"
            + "لإعادة تعيين كلمة المرور، افتح الرابط التالي (صالح لمدة ساعة واحدة):\n"
            + "https://x.test/reset-password?token=t\n\n"
            + "إذا لم تطلب ذلك، يمكنك تجاهل هذه الرسالة.");
        var staff = new InvitationEmails(PROPS).invitation(AppLanguage.AR, "النور", Role.TEACHER, "t");
        assertThat(staff.subject()).isEqualTo("دعوة للانضمام إلى النور");
        assertThat(staff.body()).isEqualTo("السلام عليكم،\n\n"
            + "تمت دعوتك للانضمام إلى «النور» بصفة معلم.\n"
            + "لقبول الدعوة، افتح الرابط التالي (صالح لمدة 7 أيام):\n"
            + "https://x.test/invitations/t\n\n"
            + "إذا لم تكن تتوقع هذه الدعوة، يمكنك تجاهل هذه الرسالة.");
        assertThat(new InvitationEmails(PROPS).invitation(AppLanguage.AR, "النور", Role.ADMIN, "t").body())
            .contains("بصفة مشرف.");
        var parent = new ParentEmails(PROPS).invitation(AppLanguage.AR, "النور", List.of("زيد", "آمنة"), "t");
        assertThat(parent.subject()).isEqualTo("متابعة أبنائك في النور");
        assertThat(parent.body()).isEqualTo("السلام عليكم،\n\n"
            + "دعتك «النور» لمتابعة حفظ: زيد، آمنة.\n"
            + "لقبول الدعوة، افتح الرابط التالي (صالح لمدة 7 أيام):\n"
            + "https://x.test/invitations/t\n\n"
            + "إذا لم تكن تتوقع هذه الدعوة، يمكنك تجاهل هذه الرسالة.");
        var linked = new ParentEmails(PROPS).linked(AppLanguage.AR, "النور", "زيد");
        assertThat(linked.subject()).isEqualTo("تمت إضافتك وليَّ أمر في النور");
        assertThat(linked.body()).isEqualTo("السلام عليكم،\n\n"
            + "أضافتك «النور» وليَّ أمر لـزيد.\n"
            + "يمكنك الآن المتابعة من قسم «أبنائي» في التطبيق.\n\n"
            + "إذا لم تكن تتوقع هذه الرسالة، يُرجى التواصل مع المؤسسة.");
    }

    private static List<String> placeholders(String text) {
        return List.copyOf(new TreeSet<>(Pattern.compile("\\{\\d}").matcher(text).results()
            .map(MatchResult::group).toList()));
    }
}
