package org.schoolfollowup.notifications.domain;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.common.i18n.Messages;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.sessions.domain.Attendance;
import org.springframework.stereotype.Component;

/**
 * The title and body a parent reads, built once on the backend in the parent's language and stored with the
 * notification. Pure; a bean only so a test can make it fail.
 */
@Component
public class NotificationText {

    static final int MAX_TITLE = 200;
    static final int MAX_BODY = 500;
    private static final String ELLIPSIS = "…";
    private static final String SEPARATOR = " · ";

    /** One Quran entry: its range already formatted for the student, and its rating label if any. */
    public record Line(EntryKind kind, String range, @Nullable String rating) {}

    public record Text(String title, String body) {}

    public NotificationType typeOf(Attendance attendance) {
        return attendance == Attendance.ABSENT || attendance == Attendance.EXCUSED
            ? NotificationType.ABSENT
            : NotificationType.SESSION_RECORDED;
    }

    public Text build(AppLanguage language, String firstName, String subjectName, Attendance attendance,
                      LocalDate date, List<Line> lines) {
        if (typeOf(attendance) == NotificationType.ABSENT) {
            String body = attendance == Attendance.EXCUSED ? "notification.excused.body" : "notification.absent.body";
            return text(Messages.get(language, "notification.absent.title", firstName),
                Messages.get(language, body, subjectName, date));
        }
        return text(Messages.get(language, "notification.session.title", firstName, subjectName),
            sessionBody(language, attendance, lines));
    }

    private static String sessionBody(AppLanguage language, Attendance attendance, List<Line> lines) {
        List<String> parts = new ArrayList<>();
        for (Line l : lines) {
            String key = switch (l.kind()) {
                case NEW -> "notification.entry.new";
                case REVISION -> "notification.entry.revision";
                case BASELINE -> null; // never part of a session
            };
            if (key != null) {
                parts.add(Messages.get(language, key, l.range()) + (l.rating() == null ? "" : " (" + l.rating() + ")"));
            }
        }
        if (parts.isEmpty()) {
            return Messages.get(language, attendance == Attendance.LATE
                ? "notification.session.late" : "notification.session.present");
        }
        return String.join(SEPARATOR, parts);
    }

    private static Text text(String title, String body) {
        return new Text(cut(title, MAX_TITLE), cut(body, MAX_BODY));
    }

    /** At most {@code max} characters; a cut text ends with an ellipsis and never splits a surrogate pair. */
    static String cut(String s, int max) {
        if (s.length() <= max) {
            return s;
        }
        int end = max - 1;
        if (Character.isHighSurrogate(s.charAt(end - 1))) {
            end--;
        }
        return s.substring(0, end) + ELLIPSIS;
    }
}
