package org.schoolfollowup.common.infra;

/** The daily mail budgets ({@link MailBudget}). Every mail is spent from exactly one. */
public enum MailBucket {

    /** Mail anyone can trigger without an account: sign-up verification, password reset, verification re-sends. */
    UNAUTHENTICATED("unauthenticated"),

    /** Mail triggered by staff: invitations and parent link / invitation notices. */
    STAFF("staff");

    private final String tag;

    MailBucket(String tag) {
        this.tag = tag;
    }

    /** Name used in logs and as the {@code bucket} tag of {@code mail.dropped}. */
    public String tag() {
        return tag;
    }
}
