package org.schoolfollowup.schedule.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.LocalTime;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.common.domain.UuidV7;

@Entity
@Table(name = "class_slot")
public class ClassSlot {

    @Id
    private UUID id;

    @Column(name = "class_id", nullable = false)
    private UUID classId;

    @Column(nullable = false)
    private int weekday;

    @Column(name = "start_time")
    private LocalTime startTime;

    @Enumerated(EnumType.STRING)
    @Column(name = "start_prayer")
    private Prayer startPrayer;

    @Column(name = "end_time")
    private LocalTime endTime;

    @Enumerated(EnumType.STRING)
    @Column(name = "end_prayer")
    private Prayer endPrayer;

    protected ClassSlot() {}

    public ClassSlot(UUID classId, Slot slot) {
        this.id = UuidV7.next();
        this.classId = classId;
        this.weekday = slot.weekday();
        this.startTime = slot.start().time();
        this.startPrayer = slot.start().prayer();
        if (slot.end() != null) {
            this.endTime = slot.end().time();
            this.endPrayer = slot.end().prayer();
        }
    }

    public UUID getId() { return id; }
    public UUID getClassId() { return classId; }

    public Slot toSlot() {
        @Nullable Point end = endTime == null && endPrayer == null ? null : new Point(endTime, endPrayer);
        return new Slot(weekday, new Point(startTime, startPrayer), end);
    }
}
