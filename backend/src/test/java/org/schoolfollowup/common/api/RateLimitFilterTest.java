package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;

/** The client key: IPv4 addresses as they are, IPv6 addresses by their /64 (one subscriber's whole network). */
class RateLimitFilterTest {

    private static String key(String forwardedFor) {
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.setRemoteAddr("127.0.0.1");
        if (forwardedFor != null) {
            request.addHeader("X-Forwarded-For", forwardedFor);
        }
        return RateLimitFilter.clientIp(request);
    }

    @Test
    void ipv4IsKeptAsIs() {
        assertThat(key("203.0.113.7")).isEqualTo("ip:203.0.113.7");
        assertThat(key(null)).isEqualTo("ip:127.0.0.1");
    }

    @Test
    void ipv6IsKeyedByItsSlash64() {
        String a = key("2001:db8:1:2:aaaa:bbbb:cccc:dddd");
        assertThat(key("2001:db8:1:2::1")).isEqualTo(a);
        assertThat(key("2001:0db8:0001:0002:ffff:ffff:ffff:ffff, 10.0.0.1")).isEqualTo(a);
        assertThat(key("[2001:db8:1:2::42]")).isEqualTo(a);
        assertThat(a).isEqualTo("ip:2001:db8:1:2::/64");
        assertThat(key("2001:db8:1:3::1")).isNotEqualTo(a);
    }

    @Test
    void ipv4MappedIpv6IsTheIpv4Address() {
        assertThat(key("::ffff:203.0.113.7")).isEqualTo("ip:203.0.113.7");
    }

    @Test
    void anythingElseIsKeptAndTruncated() {
        assertThat(key("not-an-ip")).isEqualTo("ip:not-an-ip");
        assertThat(key("x".repeat(500))).isEqualTo("ip:" + "x".repeat(64));
    }
}
