package org.schoolfollowup.schedule.api;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.IntStream;
import org.junit.jupiter.api.Test;
import org.schoolfollowup.TestcontainersConfiguration;
import org.schoolfollowup.support.Api;
import org.schoolfollowup.support.TestTenants;
import org.schoolfollowup.support.TestUsers;
import org.schoolfollowup.support.TestUsers.TestUser;
import org.schoolfollowup.tenancy.domain.Role;
import org.schoolfollowup.tenancy.infra.MembershipRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import tools.jackson.databind.JsonNode;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@Import(TestcontainersConfiguration.class)
class ScheduleIT {

    @LocalServerPort
    int port;

    @Autowired
    MembershipRepository memberships;

    private static String classes(UUID iid) {
        return "/api/v1/institutions/" + iid + "/classes";
    }

    private static String clock(int weekday, String start, String end) {
        return "{\"weekday\":" + weekday + ",\"start\":{\"time\":\"" + start + "\"}"
            + (end == null ? "" : ",\"end\":{\"time\":\"" + end + "\"}") + "}";
    }

    private static String prayer(int weekday, String start, String end) {
        return "{\"weekday\":" + weekday + ",\"start\":{\"prayer\":\"" + start + "\"}"
            + (end == null ? "" : ",\"end\":{\"prayer\":\"" + end + "\"}") + "}";
    }

    private static String slots(String... slots) {
        return "{\"slots\":[" + String.join(",", slots) + "]}";
    }

    private String newClass(Api api, TestUser admin, UUID iid, String name) throws Exception {
        var r = api.post(classes(iid), admin.accessToken(), "{\"name\":\"" + name + "\"}");
        assertThat(r.statusCode()).isEqualTo(201);
        return api.json(r).get("id").asText();
    }

    private int put(Api api, TestUser u, UUID iid, String cid, String body) throws Exception {
        return api.put(classes(iid) + "/" + cid + "/schedule", u.accessToken(), body).statusCode();
    }

    private JsonNode schedule(Api api, TestUser u, UUID iid, String cid) throws Exception {
        return api.json(api.get(classes(iid) + "/" + cid, u.accessToken())).get("schedule");
    }

    @Test
    void setReplaceClearAndSortedRead() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sch-admin");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "A");
        assertThat(schedule(api, admin, iid, cid).isArray()).isTrue();
        assertThat(schedule(api, admin, iid, cid).size()).isZero();

        var r = api.put(classes(iid) + "/" + cid + "/schedule", admin.accessToken(),
            slots(prayer(7, "MAGHRIB", "ISHA"), clock(1, "18:00", "19:00"), prayer(1, "FAJR", null),
                clock(7, "09:30", null)));
        assertThat(r.statusCode()).as(r.body()).isEqualTo(200);
        var body = api.json(r);
        assertThat(body.get("id").asText()).isEqualTo(cid);
        var s = body.get("schedule");
        assertThat(s.size()).isEqualTo(4);
        assertThat(s.get(0).get("weekday").asInt()).isEqualTo(1);
        assertThat(s.get(1).get("weekday").asInt()).isEqualTo(1);
        assertThat(s.get(2).get("weekday").asInt()).isEqualTo(7);
        assertThat(s.get(3).get("weekday").asInt()).isEqualTo(7);
        // within a day: by start, a prayer at its nominal hour (FAJR 05:00, MAGHRIB 18:45)
        assertThat(s.get(0).get("start").get("prayer").asText()).isEqualTo("FAJR");
        assertThat(s.get(0).get("start").get("time").isNull()).isTrue();
        assertThat(s.get(0).get("end").isNull()).isTrue();
        assertThat(s.get(1).get("start").get("time").asText()).isEqualTo("18:00");
        assertThat(s.get(1).get("end").get("time").asText()).isEqualTo("19:00");
        assertThat(s.get(2).get("start").get("time").asText()).isEqualTo("09:30");
        assertThat(s.get(3).get("start").get("prayer").asText()).isEqualTo("MAGHRIB");
        assertThat(s.get(3).get("end").get("prayer").asText()).isEqualTo("ISHA");
        // the same read through GET and the list
        assertThat(schedule(api, admin, iid, cid)).isEqualTo(s);
        assertThat(api.json(api.get(classes(iid), admin.accessToken())).get(0).get("schedule")).isEqualTo(s);

        // replace
        assertThat(put(api, admin, iid, cid, slots(clock(3, "16:00", "17:30")))).isEqualTo(200);
        assertThat(schedule(api, admin, iid, cid).size()).isEqualTo(1);
        // clear
        assertThat(put(api, admin, iid, cid, "{\"slots\":[]}")).isEqualTo(200);
        assertThat(schedule(api, admin, iid, cid).size()).isZero();
    }

    @Test
    void renameKeepsSlots() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sch-rename");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "Before");
        assertThat(put(api, admin, iid, cid, slots(prayer(2, "ASR", null)))).isEqualTo(200);
        var renamed = api.put(classes(iid) + "/" + cid, admin.accessToken(), "{\"name\":\"After\"}");
        assertThat(renamed.statusCode()).isEqualTo(200);
        assertThat(api.json(renamed).get("schedule").size()).isEqualTo(1);
        assertThat(schedule(api, admin, iid, cid).size()).isEqualTo(1);
    }

    @Test
    void mixedClockAndPrayerAccepted() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sch-mixed");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "A");
        String mixed = "{\"weekday\":4,\"start\":{\"prayer\":\"MAGHRIB\"},\"end\":{\"time\":\"17:00\"}}";
        assertThat(put(api, admin, iid, cid, slots(mixed))).isEqualTo(200);
        assertThat(put(api, admin, iid, cid, slots(
            "{\"weekday\":4,\"start\":{\"time\":\"05:00\"},\"end\":{\"prayer\":\"FAJR\"}}"))).isEqualTo(200);
    }

    @Test
    void validationIsAll400AndChangesNothing() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sch-val");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "A");
        assertThat(put(api, admin, iid, cid, slots(clock(1, "10:00", "11:00")))).isEqualTo(200);

        String fifteen = IntStream.range(0, 15).mapToObj(i -> clock(1 + i % 7, String.format("%02d:00", i), null))
            .collect(Collectors.joining(","));
        String[] bad = {
            slots("{\"weekday\":1,\"start\":{\"time\":\"10:00\",\"prayer\":\"FAJR\"}}"),      // both
            slots("{\"weekday\":1,\"start\":{}}"),                                              // neither
            slots("{\"weekday\":1}"),                                                          // no start
            slots("{\"weekday\":1,\"start\":{\"time\":\"10:00\"},\"end\":{}}"),                // empty end
            slots("{\"weekday\":1,\"start\":{\"time\":\"10:00\"},\"end\":{\"time\":\"09:00\",\"prayer\":\"ASR\"}}"),
            slots(clock(1, "19:00", "18:00")),
            slots(clock(1, "19:00", "19:00")),
            slots(prayer(1, "ISHA", "MAGHRIB")),
            slots(prayer(1, "ISHA", "ISHA")),
            slots(clock(1, "18:00", "19:00"), clock(1, "18:00", "19:00")),
            slots(prayer(2, "ASR", null), prayer(2, "ASR", null)),
            "{\"slots\":[" + fifteen + "]}",
            slots(clock(8, "10:00", null)),
            slots(clock(0, "10:00", null)),
            slots(clock(1, "10:00:30", null)),
            slots(clock(1, "24:00", null)),
            slots(clock(1, "7:00", null)),
            slots(clock(1, "banana", null)),
            slots(prayer(1, "TAHAJJUD", null)),
            "{}",
            "{\"slots\":null}",
            "{\"slots\":[null]}",
            "{\"slots\":[{\"weekday\":null,\"start\":{\"time\":\"10:00\"}}]}",
        };
        for (String b : bad) {
            var r = api.put(classes(iid) + "/" + cid + "/schedule", admin.accessToken(), b);
            assertThat(r.statusCode()).as(b + " -> " + r.body()).isEqualTo(400);
        }
        // a refused PUT left the old schedule alone
        var kept = schedule(api, admin, iid, cid);
        assertThat(kept.size()).isEqualTo(1);
        assertThat(kept.get(0).get("start").get("time").asText()).isEqualTo("10:00");

        // 14 slots is the limit; same time on another weekday or another end is not a duplicate
        String fourteen = IntStream.range(0, 14).mapToObj(i -> clock(1 + i % 7, String.format("%02d:00", i), null))
            .collect(Collectors.joining(","));
        assertThat(put(api, admin, iid, cid, "{\"slots\":[" + fourteen + "]}")).isEqualTo(200);
        assertThat(put(api, admin, iid, cid, slots(clock(1, "18:00", "19:00"), clock(1, "18:00", "20:00"),
            clock(2, "18:00", "19:00"), clock(1, "18:00", null)))).isEqualTo(200);
    }

    @Test
    void rolesAndTenancy() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sch-roles");
        var teacher = TestUsers.register(api, "sch-teacher");
        UUID iid = TestTenants.institution(api, admin);
        TestTenants.addMember(memberships, iid, teacher, Role.TEACHER);
        String cid = newClass(api, admin, iid, "A");
        assertThat(put(api, teacher, iid, cid, slots(prayer(1, "FAJR", null)))).isEqualTo(403);
        assertThat(schedule(api, admin, iid, cid).size()).isZero();

        var other = TestUsers.register(api, "sch-other");
        UUID otherIid = TestTenants.institution(api, other);
        assertThat(put(api, other, otherIid, cid, slots(prayer(1, "FAJR", null)))).isEqualTo(404);
        assertThat(put(api, other, iid, cid, slots(prayer(1, "FAJR", null)))).isEqualTo(404);
        assertThat(put(api, admin, iid, UUID.randomUUID().toString(), slots(prayer(1, "FAJR", null)))).isEqualTo(404);
        assertThat(api.put(classes(iid) + "/" + cid + "/schedule", null, slots()).statusCode()).isEqualTo(401);
    }

    @Test
    void archivedClassIs400() throws Exception {
        var api = new Api(port);
        var admin = TestUsers.register(api, "sch-arch");
        UUID iid = TestTenants.institution(api, admin);
        String cid = newClass(api, admin, iid, "A");
        assertThat(put(api, admin, iid, cid, slots(prayer(1, "FAJR", null)))).isEqualTo(200);
        assertThat(api.delete(classes(iid) + "/" + cid, admin.accessToken()).statusCode()).isEqualTo(204);
        assertThat(put(api, admin, iid, cid, "{\"slots\":[]}")).isEqualTo(400);
        assertThat(schedule(api, admin, iid, cid).size()).isEqualTo(1);
    }
}
