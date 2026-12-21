package org.schoolfollowup.home.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.sessions.domain.BuiltInSubjects;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.jdbc.core.JdbcTemplate;
import tools.jackson.databind.JsonNode;

/**
 * The home's today is the institution's, not the server's. The clock is pinned to 12:00 UTC: Kiritimati (UTC+14) is
 * then already on the next calendar day, while UTC, Africa/Algiers and any European server zone are not.
 */
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import({TestcontainersConfiguration.class, HomeTimezoneIT.FixedClock.class})
class HomeTimezoneIT {

    static final Instant NOON_UTC = LocalDate.now(ZoneOffset.UTC).atTime(12, 0).toInstant(ZoneOffset.UTC);
    static final ZoneId KIRITIMATI = ZoneId.of("Pacific/Kiritimati");

    /** A clock the tests move; every test sets it first. */
    static class MovableClock extends Clock {
        private volatile Instant now = NOON_UTC;

        void set(Instant instant) {
            now = instant;
        }

        @Override
        public ZoneId getZone() {
            return ZoneOffset.UTC;
        }

        @Override
        public Clock withZone(ZoneId zone) {
            return Clock.fixed(now, zone);
        }

        @Override
        public Instant instant() {
            return now;
        }
    }

    @TestConfiguration
    static class FixedClock {
        @Bean
        @Primary
        MovableClock fixedClock() {
            return new MovableClock();
        }
    }

    @Autowired
    MovableClock clock;

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Test
    void todayUsesInstitutionTimezone() throws Exception {
        clock.set(NOON_UTC);
        LocalDate localToday = LocalDate.ofInstant(NOON_UTC, KIRITIMATI);
        assertThat(localToday).as("the pinned instant must split the dates")
            .isNotEqualTo(LocalDate.ofInstant(NOON_UTC, ZoneId.systemDefault()))
            .isNotEqualTo(LocalDate.ofInstant(NOON_UTC, ZoneId.of("Africa/Algiers")));

        Api api = new Api(port);
        TestUser admin = TestUsers.register(api, "home-tz");
        String t = admin.accessToken();
        var created = api.post("/api/v1/institutions", t,
            "{\"name\":\"Kiritimati " + UUID.randomUUID() + "\",\"kind\":\"MOSQUE\",\"timezone\":\"Pacific/Kiritimati\"}");
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        String base = "/api/v1/institutions/" + api.json(created).get("id").asText();
        var c = api.post(base + "/classes", t, "{\"name\":\"Alpha\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        String cid = api.json(c).get("id").asText();
        var assign = api.put(base + "/classes/" + cid + "/teachers", t, "{\"userIds\":[\"" + admin.id() + "\"]}");
        assertThat(assign.statusCode()).as(assign.body()).isEqualTo(200);
        var s = api.post(base + "/students", t,
            "{\"firstName\":\"Amy\",\"lastName\":\"Alaoui\",\"gender\":\"MALE\",\"classId\":\"" + cid + "\"}");
        assertThat(s.statusCode()).as(s.body()).isEqualTo(201);
        String sid = api.json(s).get("id").asText();
        jdbc.update("update enrollment set start_date = start_date - 60 where student_id = ?", UUID.fromString(sid));
        var ses = api.put(base + "/sessions/" + UUID.randomUUID(), t, "{\"classId\":\"" + cid + "\",\"subjectId\":\""
            + BuiltInSubjects.QURAN_ID + "\",\"date\":\"" + localToday + "\",\"students\":[{\"studentId\":\"" + sid
            + "\",\"attendance\":\"PRESENT\",\"entries\":[]}]}");
        assertThat(ses.statusCode()).as(ses.body()).isEqualTo(200);

        var r = api.get(base + "/home", t);
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        JsonNode h = api.json(r);
        assertThat(h.get("today").asText()).isEqualTo(localToday.toString());
        JsonNode cls = h.get("teacher").get("classes").get(0);
        assertThat(cls.get("lastSessionDate").asText()).isEqualTo(localToday.toString());
        assertThat(cls.get("recordedToday").asBoolean()).isTrue();
    }

    /**
     * 23:30 UTC: the server's (UTC) date is still D, Algiers is already on D+1. Today, next and the hours follow
     * Algiers.
     */
    @Test
    void scheduleFollowsTheInstitutionDateNearMidnight() throws Exception {
        Instant late = LocalDate.now(ZoneOffset.UTC).atTime(23, 30).toInstant(ZoneOffset.UTC);
        clock.set(late);
        LocalDate serverDay = LocalDate.ofInstant(late, ZoneOffset.UTC);
        LocalDate algiersDay = LocalDate.ofInstant(late, ZoneId.of("Africa/Algiers"));
        assertThat(algiersDay).isEqualTo(serverDay.plusDays(1));
        int serverDow = serverDay.getDayOfWeek().getValue();
        int algiersDow = algiersDay.getDayOfWeek().getValue();

        Api api = new Api(port);
        TestUser admin = TestUsers.register(api, "home-tz-sched");
        String t = admin.accessToken();
        var created = api.post("/api/v1/institutions", t,
            "{\"name\":\"Algiers " + UUID.randomUUID() + "\",\"kind\":\"MOSQUE\"}");
        assertThat(created.statusCode()).as(created.body()).isEqualTo(201);
        String base = "/api/v1/institutions/" + api.json(created).get("id").asText();
        assertThat(api.put(base + "/prayer-settings", t, "{\"wilaya\":\"16\",\"corrections\":{}}").statusCode())
            .isEqualTo(200);
        String both = newClass(api, base, t, admin, "A both");
        String serverOnly = newClass(api, base, t, admin, "B server day only");
        put(api, base, t, both, "{\"weekday\":" + serverDow + ",\"start\":{\"time\":\"09:00\"}},"
            + "{\"weekday\":" + algiersDow + ",\"start\":{\"prayer\":\"MAGHRIB\"},\"end\":{\"prayer\":\"ISHA\"}}");
        put(api, base, t, serverOnly, "{\"weekday\":" + serverDow + ",\"start\":{\"time\":\"10:00\"}}");

        var settings = new org.schoolfollowup.schedule.domain.PrayerSettings("16", java.util.Map.of());
        var hhmm = java.time.format.DateTimeFormatter.ofPattern("HH:mm");
        JsonNode classes = api.json(api.get(base + "/home", t)).get("teacher").get("classes");
        JsonNode a = classes.get(0);
        assertThat(a.get("name").asText()).isEqualTo("A both");
        assertThat(a.get("today")).hasSize(1);
        JsonNode today = a.get("today").get(0);
        assertThat(today.get("date").asText()).isEqualTo(algiersDay.toString());
        assertThat(today.get("startsAt").asText()).isEqualTo(org.schoolfollowup.schedule.domain.PrayerHours
            .at(settings, ZoneId.of("Africa/Algiers"), algiersDay, org.schoolfollowup.schedule.domain.Prayer.MAGHRIB)
            .orElseThrow().format(hhmm));
        assertThat(today.get("endsAt").asText()).isEqualTo(org.schoolfollowup.schedule.domain.PrayerHours
            .at(settings, ZoneId.of("Africa/Algiers"), algiersDay, org.schoolfollowup.schedule.domain.Prayer.ISHA)
            .orElseThrow().format(hhmm));
        assertThat(a.get("next").get("date").asText()).isEqualTo(algiersDay.toString());
        JsonNode b = classes.get(1);
        assertThat(b.get("today")).isEmpty();
        assertThat(b.get("next").get("date").asText()).isEqualTo(serverDay.plusDays(7).toString());
        assertThat(api.json(api.get(base + "/home", t)).get("teacher").get("expectedTodayCount").asInt()).isEqualTo(1);

        for (JsonNode slot : api.json(api.get(base + "/classes/" + both, t)).get("schedule")) {
            assertThat(slot.get("nextDate").asText()).isEqualTo(
                slot.get("weekday").asInt() == algiersDow ? algiersDay.toString() : serverDay.plusDays(7).toString());
        }
    }

    private static String newClass(Api api, String base, String token, TestUser admin, String name) throws Exception {
        var c = api.post(base + "/classes", token, "{\"name\":\"" + name + "\"}");
        assertThat(c.statusCode()).as(c.body()).isEqualTo(201);
        String cid = api.json(c).get("id").asText();
        var assign = api.put(base + "/classes/" + cid + "/teachers", token, "{\"userIds\":[\"" + admin.id() + "\"]}");
        assertThat(assign.statusCode()).as(assign.body()).isEqualTo(200);
        return cid;
    }

    private static void put(Api api, String base, String token, String cid, String slots) throws Exception {
        var r = api.put(base + "/classes/" + cid + "/schedule", token, "{\"slots\":[" + slots + "]}");
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
    }
}
