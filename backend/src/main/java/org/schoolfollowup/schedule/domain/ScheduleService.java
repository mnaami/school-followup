package org.schoolfollowup.schedule.domain;

import java.time.LocalTime;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.roster.domain.ClassService;
import org.schoolfollowup.schedule.infra.ClassSlotRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ScheduleService {

    public static final int MAX_SLOTS = 14;

    /** Display order only, used to keep a day's slots in a stable order. Real hours come from the prayer settings. */
    private static final Map<Prayer, LocalTime> NOMINAL = Map.of(
        Prayer.FAJR, LocalTime.of(5, 0), Prayer.DHUHR, LocalTime.of(12, 30), Prayer.ASR, LocalTime.of(15, 45),
        Prayer.MAGHRIB, LocalTime.of(18, 45), Prayer.ISHA, LocalTime.of(20, 15));

    private static final Comparator<Slot> ORDER = Comparator.comparingInt(Slot::weekday)
        .thenComparing(s -> nominal(s.start()))
        .thenComparing(s -> s.end() == null ? LocalTime.MAX : nominal(s.end()));

    private final ClassSlotRepository slots;
    private final ClassService classes;

    public ScheduleService(ClassSlotRepository slots, ClassService classes) {
        this.slots = slots;
        this.classes = classes;
    }

    /**
     * Replaces the whole weekly schedule of a class. Locks the class row (404 other institution, 400 archived), so
     * concurrent PUTs run one after the other. Everything is validated before anything is written.
     */
    @Transactional
    public void replace(UUID iid, UUID classId, List<Slot> wanted) {
        classes.requireActiveClass(iid, classId);
        validate(wanted);
        slots.deleteAllByClassId(classId);
        slots.saveAll(wanted.stream().map(s -> new ClassSlot(classId, s)).toList());
    }

    /** The slots of the given classes in one query, each list sorted Monday to Sunday and then by start; no key without slots. */
    @Transactional(readOnly = true)
    public Map<UUID, List<Slot>> slotsOf(Collection<UUID> classIds) {
        Map<UUID, List<Slot>> byClass = new HashMap<>();
        if (classIds.isEmpty()) {
            return byClass;
        }
        // The row id (UUIDv7, time-ordered) breaks ties the same way on every read.
        slots.findByClassIdIn(classIds).stream()
            .sorted(Comparator.comparing(ClassSlot::toSlot, ORDER).thenComparing(ClassSlot::getId))
            .forEach(row -> byClass.computeIfAbsent(row.getClassId(), k -> new java.util.ArrayList<>()).add(row.toSlot()));
        return byClass;
    }

    private static void validate(List<Slot> wanted) {
        if (wanted.size() > MAX_SLOTS) {
            throw new BadRequestException("A class has at most " + MAX_SLOTS + " slots");
        }
        Set<Slot> seen = new HashSet<>();
        for (Slot s : wanted) {
            if (s.weekday() < 1 || s.weekday() > 7) {
                throw new BadRequestException("weekday must be 1 (Monday) to 7 (Sunday)");
            }
            checkPoint(s.start(), "start");
            if (s.end() != null) {
                checkPoint(s.end(), "end");
                checkOrder(s.start(), s.end());
            }
            if (!seen.add(s)) {
                throw new BadRequestException("The same slot is listed twice");
            }
        }
    }

    private static void checkPoint(Point p, String name) {
        if (p == null || (p.time() == null) == (p.prayer() == null)) {
            throw new BadRequestException(name + " needs exactly one of time or prayer");
        }
        if (p.time() != null && (p.time().getSecond() != 0 || p.time().getNano() != 0)) {
            throw new BadRequestException(name + " time must be whole minutes");
        }
    }

    /** Two clock times or two prayers must go strictly forward; a mix cannot be compared before the hours are known. */
    private static void checkOrder(Point start, Point end) {
        if (start.time() != null && end.time() != null && !end.time().isAfter(start.time())) {
            throw new BadRequestException("end must be after start");
        }
        if (start.prayer() != null && end.prayer() != null && end.prayer().ordinal() <= start.prayer().ordinal()) {
            throw new BadRequestException("end must be after start");
        }
    }

    private static LocalTime nominal(Point p) {
        return p.time() != null ? p.time() : NOMINAL.get(p.prayer());
    }
}
