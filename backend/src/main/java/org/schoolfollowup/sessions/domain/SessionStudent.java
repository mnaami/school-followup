package org.schoolfollowup.sessions.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import java.io.Serializable;
import java.util.UUID;

/** A student's attendance and notes in one session; composite key (session, student). */
@Entity
@Table(name = "session_student")
@IdClass(SessionStudent.Key.class)
public class SessionStudent {

    public record Key(UUID sessionId, UUID studentId) implements Serializable {}

    @Id
    @Column(name = "session_id")
    private UUID sessionId;

    @Id
    @Column(name = "student_id")
    private UUID studentId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Attendance attendance;

    @Column(name = "teacher_note")
    private String teacherNote;

    @Column(name = "private_note")
    private String privateNote;

    protected SessionStudent() {}

    public SessionStudent(UUID sessionId, UUID studentId, Attendance attendance, String teacherNote, String privateNote) {
        this.sessionId = sessionId;
        this.studentId = studentId;
        this.attendance = attendance;
        this.teacherNote = teacherNote;
        this.privateNote = privateNote;
    }

    public UUID getSessionId() { return sessionId; }
    public UUID getStudentId() { return studentId; }
    public Attendance getAttendance() { return attendance; }
    public String getTeacherNote() { return teacherNote; }
    public String getPrivateNote() { return privateNote; }
}
