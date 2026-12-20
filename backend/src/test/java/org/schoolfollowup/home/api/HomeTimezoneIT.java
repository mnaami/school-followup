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

    @TestConfiguration
    static class FixedClock {
        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOON_UTC, ZoneOffset.UTC);
        }
    }

    @LocalServerPort
    int port;

    @Autowired
    JdbcTemplate jdbc;

    @Test
    void todayUsesInstitutionTimezone() throws Exception {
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
}
