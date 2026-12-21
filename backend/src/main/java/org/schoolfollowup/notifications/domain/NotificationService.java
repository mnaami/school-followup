package org.schoolfollowup.notifications.domain;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeParseException;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.EnumMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Executor;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.auth.domain.AppUser;
import org.schoolfollowup.auth.infra.AppUserRepository;
import org.schoolfollowup.common.api.BadRequestException;
import org.schoolfollowup.common.api.NotFoundException;
import org.schoolfollowup.common.domain.UuidV7;
import org.schoolfollowup.common.i18n.AppLanguage;
import org.schoolfollowup.notifications.domain.NotificationText.Line;
import org.schoolfollowup.notifications.domain.NotificationText.Text;
import org.schoolfollowup.notifications.infra.DeviceTokenRepository;
import org.schoolfollowup.notifications.infra.NotificationRepository;
import org.schoolfollowup.parents.domain.ParentLinkService;
import org.schoolfollowup.parents.domain.ParentUnlinked;
import org.schoolfollowup.progress.domain.EffectiveRiwaya;
import org.schoolfollowup.progress.domain.RangeFormatter;
import org.schoolfollowup.quran.domain.AyahRange;
import org.schoolfollowup.quran.domain.QuranStructure;
import org.schoolfollowup.quran.infra.QuranReference;
import org.schoolfollowup.roster.domain.Student;
import org.schoolfollowup.roster.infra.StudentRepository;
import org.schoolfollowup.sessions.domain.RatingLevel;
import org.schoolfollowup.sessions.domain.SessionDeleted;
import org.schoolfollowup.sessions.domain.SessionLock;
import org.schoolfollowup.sessions.domain.SessionSaved;
import org.schoolfollowup.sessions.domain.SessionSaved.EntryOutcome;
import org.schoolfollowup.sessions.domain.SessionSaved.StudentOutcome;
import org.schoolfollowup.sessions.domain.Subject;
import org.schoolfollowup.sessions.infra.RatingLevelRepository;
import org.schoolfollowup.sessions.infra.SessionRepository;
import org.schoolfollowup.sessions.infra.SubjectRepository;
import org.schoolfollowup.tenancy.domain.Institution;
import org.schoolfollowup.tenancy.infra.InstitutionRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.data.domain.PageRequest;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Parents' in-app notifications and their devices' push tokens.
 *
 * <p>A saved session becomes one notification per linked parent per student, created after the session commits in
 * a transaction of its own. Nothing here can fail or roll back the save: every error is logged (ids only) and
 * dropped. A re-save never notifies again (unique key (user, session, student)), but it corrects what was said: the
 * text and type follow the session, students taken out of the session lose their rows, and a deleted session takes
 * its notifications with it. Only new rows are pushed.
 */
@Service
public class NotificationService {

    private static final Logger log = LoggerFactory.getLogger(NotificationService.class);

    static final int DEFAULT_LIMIT = 30;
    static final int MAX_LIMIT = 50;
    /** Sessions dated before the institution's today minus this many days are old news. */
    static final int NOTIFY_WITHIN_DAYS = 2;

    public record Page(List<Notification> items, long unreadCount) {}

    private final NotificationRepository notifications;
    private final DeviceTokenRepository tokens;
    private final ParentLinkService parents;
    private final AppUserRepository users;
    private final InstitutionRepository institutions;
    private final StudentRepository students;
    private final SubjectRepository subjects;
    private final SessionRepository sessions;
    private final RatingLevelRepository levels;
    private final QuranReference quran;
    private final NotificationText text;
    private final ApplicationEventPublisher events;
    private final TransactionTemplate newTx;
    private final Clock clock;
    private final Executor executor;

    public NotificationService(NotificationRepository notifications, DeviceTokenRepository tokens,
                               ParentLinkService parents, AppUserRepository users,
                               InstitutionRepository institutions,
                               StudentRepository students, SubjectRepository subjects, SessionRepository sessions,
                               RatingLevelRepository levels,
                               QuranReference quran, NotificationText text, ApplicationEventPublisher events,
                               PlatformTransactionManager txManager, Clock clock,
                               @Qualifier("notificationExecutor") Executor executor) {
        this.notifications = notifications;
        this.tokens = tokens;
        this.parents = parents;
        this.users = users;
        this.institutions = institutions;
        this.students = students;
        this.subjects = subjects;
        this.sessions = sessions;
        this.levels = levels;
        this.quran = quran;
        this.text = text;
        this.events = events;
        this.newTx = new TransactionTemplate(txManager);
        this.newTx.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
        this.clock = clock;
        this.executor = executor;
    }

    /**
     * After the session commits, hands the work to the notification executor (the save never waits for it). If that
     * queue is full the work is dropped and the ids are logged.
     */
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
    public void on(SessionSaved event) {
        try {
            executor.execute(() -> createAndAnnounce(event));
        } catch (RuntimeException e) {
            log.warn("Notification queue full: notifications for session {} of institution {} dropped ({})",
                event.sessionId(), event.institutionId(), e.getClass().getSimpleName());
        }
    }

    /** Publishes {@link NotificationCreated} once the new rows have committed. */
    void createAndAnnounce(SessionSaved event) {
        List<UUID> created;
        try {
            created = newTx.execute(status -> create(event));
        } catch (RuntimeException e) {
            // No message or stack trace: they may carry names. The ids are enough to find the session.
            log.warn("Notifications for session {} of institution {} failed ({})", event.sessionId(),
                event.institutionId(), e.getClass().getSimpleName());
            return;
        }
        if (created == null || created.isEmpty()) {
            return;
        }
        try {
            events.publishEvent(new NotificationCreated(created));
        } catch (RuntimeException e) {
            log.warn("Handling {} new notifications of session {} failed ({})", created.size(), event.sessionId(),
                e.getClass().getSimpleName());
        }
    }

    /**
     * Brings the session's notifications in line with the save, under the session's advisory lock (so it never
     * interleaves with a save or delete of the same session): rows of students no longer in the session go; existing
     * rows are corrected in place (any session date); missing rows are inserted only for a recent session. Returns
     * the ids actually inserted: only those are pushed, a correction never is.
     */
    private List<UUID> create(SessionSaved event) {
        UUID iid = event.institutionId();
        UUID sessionId = event.sessionId();
        notifications.lockSession(SessionLock.key(sessionId));
        if (!sessions.existsById(sessionId)) {
            // Deleted after this save committed; the delete already removed the rows.
            notifications.deleteBySession(iid, sessionId);
            return List.of();
        }
        List<UUID> inSession = event.students().stream().map(StudentOutcome::studentId).toList();
        if (inSession.isEmpty()) {
            notifications.deleteBySession(iid, sessionId);
            return List.of();
        }
        notifications.deleteBySessionExcept(iid, sessionId, inSession);
        Institution inst = institutions.findById(iid).orElse(null);
        if (inst == null) {
            return List.of();
        }
        LocalDate today = LocalDate.now(clock.withZone(ZoneId.of(inst.getTimezone())));
        boolean recent = !event.date().isBefore(today.minusDays(NOTIFY_WITHIN_DAYS));
        if (!recent && !notifications.existsBySessionId(sessionId)) {
            return List.of();
        }
        Map<UUID, List<UUID>> parentsByStudent = parents.parentsOf(inSession);
        if (parentsByStudent.isEmpty()) {
            return List.of();
        }
        Subject subject = subjects.findById(event.subjectId()).orElseThrow();
        Map<UUID, Student> byId = students.findByInstitutionIdAndIdIn(iid, parentsByStudent.keySet()).stream()
            .collect(Collectors.toMap(Student::getId, Function.identity()));
        Map<UUID, RatingLevel> ratings = ratings(iid, event);
        Map<UUID, AppLanguage> languages = users.findAllById(
                parentsByStudent.values().stream().flatMap(List::stream).collect(Collectors.toSet())).stream()
            .collect(Collectors.toMap(AppUser::getId, AppUser::getLanguage));

        // Rows of one save get distinct, ordered timestamps (1 µs apart) so paging by createdAt never splits a tie.
        Instant base = clock.instant().truncatedTo(ChronoUnit.MICROS);
        int seq = 0;
        List<UUID> created = new ArrayList<>();
        for (StudentOutcome outcome : event.students()) {
            List<UUID> parentIds = parentsByStudent.get(outcome.studentId());
            Student student = byId.get(outcome.studentId());
            if (parentIds == null || student == null) {
                continue;
            }
            Map<AppLanguage, Text> texts = new EnumMap<>(AppLanguage.class);
            String type = text.typeOf(outcome.attendance()).name();
            for (UUID parentId : parentIds) {
                Text t = texts.computeIfAbsent(languages.getOrDefault(parentId, AppLanguage.DEFAULT),
                    language -> text.build(language, student.getFirstName(), subject.name(language),
                        outcome.attendance(), event.date(),
                        lines(inst, student, outcome.entries(), ratings, language)));
                if (notifications.correct(parentId, sessionId, student.getId(), type, t.title(), t.body()) > 0
                    || !recent) {
                    continue;
                }
                UUID id = UuidV7.next();
                if (notifications.insertIfAbsent(id, parentId, type, student.getId(), sessionId, iid,
                    t.title(), t.body(), base.plus(seq++, ChronoUnit.MICROS)) == 1) {
                    created.add(id);
                }
            }
        }
        return created;
    }

    /**
     * In the delete's transaction, which holds the session's advisory lock: the session's notifications go with it.
     * A save's notification work still queued takes that lock after the delete commits, finds no session and writes
     * nothing, so no notification outlives its session.
     */
    @EventListener
    @Transactional
    public void on(SessionDeleted event) {
        notifications.deleteBySession(event.institutionId(), event.sessionId());
    }

    private Map<UUID, RatingLevel> ratings(UUID iid, SessionSaved event) {
        Set<UUID> ids = new HashSet<>();
        event.students().forEach(s -> s.entries().stream().map(EntryOutcome::ratingLevelId)
            .filter(Objects::nonNull).forEach(ids::add));
        if (ids.isEmpty()) {
            return Map.of();
        }
        return levels.findByInstitutionIdAndIdIn(iid, ids).stream()
            .collect(Collectors.toMap(RatingLevel::getId, Function.identity()));
    }

    /** Ranges in the student's effective riwaya and tracking unit, as the progress screens show them. */
    private List<Line> lines(Institution inst, Student s, List<EntryOutcome> entries,
                             Map<UUID, RatingLevel> ratings, AppLanguage language) {
        if (entries.isEmpty()) {
            return List.of();
        }
        QuranStructure q = quran.structure(EffectiveRiwaya.of(inst, s));
        return entries.stream()
            .map(e -> new Line(e.kind(), RangeFormatter.format(q, s.getTrackingUnit(),
                new AyahRange(e.fromIdx(), e.toIdx()), language), rating(ratings, e.ratingLevelId(), language)))
            .toList();
    }

    private static @Nullable String rating(Map<UUID, RatingLevel> ratings, @Nullable UUID levelId,
                                           AppLanguage language) {
        RatingLevel level = levelId == null ? null : ratings.get(levelId);
        return level == null ? null : level.label(language);
    }

    /** In the unlink's transaction: the parent loses what they were told about that child. */
    @EventListener
    @Transactional
    public void on(ParentUnlinked event) {
        notifications.deleteByUserAndStudent(event.parentUserId(), event.studentId());
    }

    /** Newest first; {@code before} is an exclusive ISO instant, {@code limit} 1..50 (default 30). */
    @Transactional(readOnly = true)
    public Page list(UUID userId, @Nullable String before, @Nullable Integer limit) {
        int size = limit == null ? DEFAULT_LIMIT : limit;
        if (size < 1 || size > MAX_LIMIT) {
            throw new BadRequestException("limit must be between 1 and " + MAX_LIMIT);
        }
        PageRequest page = PageRequest.of(0, size);
        Instant cursor = parseInstant(before);
        List<Notification> items = cursor == null
            ? notifications.newest(userId, page)
            : notifications.newestBefore(userId, cursor, page);
        return new Page(items, notifications.countByUserIdAndReadAtIsNull(userId));
    }

    /** The user's unread notifications, as the list reports them. */
    @Transactional(readOnly = true)
    public long unreadCount(UUID userId) {
        return notifications.countByUserIdAndReadAtIsNull(userId);
    }

    /** Idempotent; someone else's or an unknown notification is 404. */
    @Transactional
    public void markRead(UUID userId, UUID notificationId) {
        if (!notifications.existsByIdAndUserId(notificationId, userId)) {
            throw new NotFoundException("Notification not found");
        }
        notifications.markRead(notificationId, userId, clock.instant());
    }

    @Transactional
    public void markAllRead(UUID userId) {
        notifications.markAllRead(userId, clock.instant());
    }

    /** Devices are shared: a known token moves to the caller. */
    @Transactional
    public void registerToken(UUID userId, DevicePlatform platform, String token) {
        tokens.upsert(UuidV7.next(), userId, platform.name(), token, clock.instant());
    }

    /** Only the caller's own token; anything else is silently left alone. */
    @Transactional
    public void removeToken(UUID userId, String token) {
        tokens.deleteOwn(userId, token);
    }

    private static @Nullable Instant parseInstant(@Nullable String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return OffsetDateTime.parse(value.trim()).toInstant();
        } catch (DateTimeParseException e) {
            throw new BadRequestException("before must be an ISO date-time");
        }
    }
}
