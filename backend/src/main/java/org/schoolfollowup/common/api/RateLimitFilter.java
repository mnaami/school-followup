package org.schoolfollowup.common.api;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.Inet6Address;
import java.net.InetAddress;
import java.util.List;
import org.schoolfollowup.common.infra.RateLimiter;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.HttpMethod;
import org.springframework.http.server.PathContainer;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.servlet.HandlerExceptionResolver;
import org.springframework.web.util.pattern.PathPattern;
import org.springframework.web.util.pattern.PathPatternParser;

/**
 * Limits the endpoints that send email or guess passwords. Registered without an order, so it runs after Spring
 * Security: per-user limits read the authenticated JWT, and unauthenticated calls to them were already refused.
 * A 429 is rendered by {@link ApiExceptionHandler} like every other problem.
 *
 * <p>Per-email limiting of forgot-password happens in the auth service, which already parses the body.
 */
@Component
public class RateLimitFilter extends OncePerRequestFilter {

    /** Longer values are not IP addresses; truncated so a forged header cannot make huge cache keys. */
    private static final int MAX_KEY_LENGTH = 64;

    private enum Key { IP, USER }

    private record Rule(PathPattern path, String limit, Key key) {}

    private static final PathPatternParser PARSER = PathPatternParser.defaultInstance;
    private static final List<Rule> RULES = List.of(
        new Rule(PARSER.parse("/api/v1/auth/register"), RateLimiter.REGISTER, Key.IP),
        new Rule(PARSER.parse("/api/v1/auth/login"), RateLimiter.LOGIN, Key.IP),
        new Rule(PARSER.parse("/api/v1/auth/password/forgot"), RateLimiter.FORGOT_IP, Key.IP),
        new Rule(PARSER.parse("/api/v1/auth/email/verify/request"), RateLimiter.VERIFY_REQUEST, Key.USER),
        new Rule(PARSER.parse("/api/v1/institutions/{iid}/invitations"), RateLimiter.INVITATIONS, Key.USER),
        new Rule(PARSER.parse("/api/v1/institutions/{iid}/students/{sid}/parents"), RateLimiter.INVITATIONS, Key.USER));

    private final RateLimiter limiter;
    private final HandlerExceptionResolver resolver;

    public RateLimitFilter(RateLimiter limiter,
                           @Qualifier("handlerExceptionResolver") HandlerExceptionResolver resolver) {
        this.limiter = limiter;
        this.resolver = resolver;
    }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        return !HttpMethod.POST.matches(request.getMethod()) || !request.getRequestURI().startsWith("/api/");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        PathContainer path = PathContainer.parsePath(request.getRequestURI().substring(request.getContextPath().length()));
        for (Rule rule : RULES) {
            if (rule.path().matches(path)) {
                try {
                    limiter.check(rule.limit(), rule.key() == Key.USER ? userKey(request) : clientIp(request));
                } catch (TooManyRequestsException e) {
                    resolver.resolveException(request, response, null, e);
                    return;
                }
                break;
            }
        }
        chain.doFilter(request, response);
    }

    /**
     * The client address. In production Caddy overwrites {@code X-Forwarded-For} with the real client IP, so its first
     * value is trustworthy there; without the header (local runs) the socket address is used.
     *
     * <p>An IPv6 address is keyed by its /64: one subscriber usually holds a whole /64 and could otherwise rotate
     * through unlimited buckets. IPv4 addresses (IPv4-mapped ones too) are kept as they are.
     */
    public static String clientIp(HttpServletRequest request) {
        String forwarded = request.getHeader("X-Forwarded-For");
        String ip = request.getRemoteAddr();
        if (forwarded != null) {
            int comma = forwarded.indexOf(',');
            String first = (comma < 0 ? forwarded : forwarded.substring(0, comma)).trim();
            if (!first.isEmpty()) {
                ip = first;
            }
        }
        return "ip:" + network(ip.length() > MAX_KEY_LENGTH ? ip.substring(0, MAX_KEY_LENGTH) : ip);
    }

    /** The /64 of an IPv6 literal, the IPv4 address of an IPv4-mapped one, anything else unchanged. Never resolves. */
    private static String network(String ip) {
        String literal = ip.startsWith("[") && ip.endsWith("]") ? ip.substring(1, ip.length() - 1) : ip;
        if (literal.indexOf(':') < 0) {
            return ip;
        }
        InetAddress address;
        try {
            address = InetAddress.ofLiteral(literal); // a literal only: no DNS lookup for a forged header
        } catch (IllegalArgumentException e) {
            return ip;
        }
        if (!(address instanceof Inet6Address)) {
            return address.getHostAddress();
        }
        byte[] b = address.getAddress();
        StringBuilder prefix = new StringBuilder();
        for (int i = 0; i < 8; i += 2) {
            prefix.append(Integer.toHexString(((b[i] & 0xff) << 8) | (b[i + 1] & 0xff))).append(':');
        }
        return prefix.append(":/64").toString();
    }

    private static String userKey(HttpServletRequest request) {
        if (SecurityContextHolder.getContext().getAuthentication() instanceof JwtAuthenticationToken jwt) {
            return "user:" + jwt.getToken().getSubject();
        }
        return clientIp(request);
    }
}
