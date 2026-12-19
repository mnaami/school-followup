package org.schoolfollowup.roster.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalDate;
import java.util.UUID;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "enrollment")
public class Enrollment {

    @Id
    private UUID id;

    @Column(name = "student_id", nullable = false)
    private UUID studentId;

    @Column(name = "class_id", nullable = false)
    private UUID classId;

    @Column(name = "start_date", nullable = false)
    private LocalDate startDate;

    @Column(name = "end_date")
    private LocalDate endDate;

    protected Enrollment() {}

    public Enrollment(UUID studentId, UUID classId, LocalDate startDate) {
        this.id = UuidV7.next();
        this.studentId = studentId;
        this.classId = classId;
        this.startDate = startDate;
    }

    public void close(LocalDate date) {
        this.endDate = date;
    }

    public UUID getId() { return id; }
    public UUID getStudentId() { return studentId; }
    public UUID getClassId() { return classId; }
    public LocalDate getStartDate() { return startDate; }
    public LocalDate getEndDate() { return endDate; }
}
