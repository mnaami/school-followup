package org.schoolfollowup.common.infra;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.auth.domain.AccountEmails;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.parents.domain.ParentEmails;
import org.schoolfollowup.tenancy.domain.InvitationEmails;
import org.schoolfollowup.tenancy.domain.Role;

/** Every emailed link is {web-app origin}/{route}: path URLs, no fragment, never the API port. */
class EmailLinksTest {

    private static final String ORIGIN = "https://hifz.verathic.com";
    private static final Pattern URL = Pattern.compile("https?://\\S+");

    private final AppProperties props = new AppProperties(ORIGIN + "/");

    private static String linkIn(String body) {
        Matcher m = URL.matcher(body);
        assertThat(m.find()).as("a link in the body").isTrue();
        String link = m.group();
        assertThat(m.find()).as("exactly one link").isFalse();
        return link;
    }

    private static void assertWebLink(String body, String expected) {
        String link = linkIn(body);
        assertThat(link).isEqualTo(expected).doesNotContain("#").doesNotContain(":8080");
    }

    @Test
    void invitationLinkIsAPathOnTheWebOrigin() {
        var c = new InvitationEmails(props).invitation(AppLanguage.AR, "مدرسة", Role.TEACHER, "tok123");
        assertWebLink(c.body(), ORIGIN + "/invitations/tok123");
    }

    @Test
    void parentInvitationLinkIsAPathOnTheWebOrigin() {
        var c = new ParentEmails(props).invitation(AppLanguage.AR, "مدرسة", List.of("أحمد"), "tok456");
        assertWebLink(c.body(), ORIGIN + "/invitations/tok456");
    }

    @Test
    void verificationLinkIsAPathOnTheWebOrigin() {
        var c = new AccountEmails(props).verification(AppLanguage.EN, "tok789");
        assertWebLink(c.body(), ORIGIN + "/verify-email?token=tok789");
    }

    @Test
    void passwordResetLinkIsAPathOnTheWebOrigin() {
        var c = new AccountEmails(props).passwordReset(AppLanguage.AR, "tokabc");
        assertWebLink(c.body(), ORIGIN + "/reset-password?token=tokabc");
    }

    @Test
    void localDefaultDoesNotPointAtTheApiPort() {
        // The dev default must also be the web app, not the backend (links never show the backend address).
        var c = new AccountEmails(new AppProperties(null)).verification(AppLanguage.EN, "t");
        assertThat(linkIn(c.body())).doesNotContain(":8080").doesNotContain("#");
    }
}
