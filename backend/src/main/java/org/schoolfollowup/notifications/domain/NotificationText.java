package org.schoolfollowup.notifications.domain;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.progress.domain.EntryKind;
import org.schoolfollowup.sessions.domain.Attendance;
import org.springframework.stereotype.Component;

/**
 * The Arabic title and body a parent reads, built once on the backend and stored with the notification. Pure; a
 * bean only so a test can make it fail.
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

    public Text build(String firstName, String subjectName, Attendance attendance, LocalDate date, List<Line> lines) {
        if (typeOf(attendance) == NotificationType.ABSENT) {
            String verb = attendance == Attendance.EXCUSED ? "غاب بعذر" : "غاب";
            return text(firstName + " — غياب", verb + " عن حصة " + subjectName + " يوم " + date);
        }
        return text(firstName + " — حصة " + subjectName, sessionBody(attendance, lines));
    }

    private static String sessionBody(Attendance attendance, List<Line> lines) {
        List<String> parts = new ArrayList<>();
        for (Line l : lines) {
            String prefix = switch (l.kind()) {
                case NEW -> "حفظ: ";
                case REVISION -> "مراجعة: ";
                case BASELINE -> null; // never part of a session
            };
            if (prefix != null) {
                parts.add(prefix + l.range() + (l.rating() == null ? "" : " (" + l.rating() + ")"));
            }
        }
        if (parts.isEmpty()) {
            return attendance == Attendance.LATE ? "متأخر" : "حاضر";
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
