package org.schoolfollowup.common.api;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletRequestWrapper;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Collections;
import java.util.Enumeration;
import org.springframework.http.HttpHeaders;
import org.springframework.web.filter.OncePerRequestFilter;

/**
 * Passes the Prometheus scrape on with an Accept header Spring can parse (see {@link AcceptHeaderNormalizer}).
 * Not a component: it is registered only in the management child context, for the prometheus endpoint, by
 * {@code org.schoolfollowup_management.PrometheusAcceptHeaderConfiguration}.
 */
public class PrometheusAcceptHeaderFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
        throws ServletException, IOException {
        Enumeration<String> values = request.getHeaders(HttpHeaders.ACCEPT);
        String original = values == null || !values.hasMoreElements()
            ? null : String.join(",", Collections.list(values));
        String normalized = AcceptHeaderNormalizer.normalize(original);
        if (normalized.equals(original)) {
            chain.doFilter(request, response);
        } else {
            chain.doFilter(new AcceptOverride(request, normalized), response);
        }
    }

    private static final class AcceptOverride extends HttpServletRequestWrapper {

        private final String accept;

        AcceptOverride(HttpServletRequest request, String accept) {
            super(request);
            this.accept = accept;
        }

        @Override
        public String getHeader(String name) {
            return HttpHeaders.ACCEPT.equalsIgnoreCase(name) ? accept : super.getHeader(name);
        }

        @Override
        public Enumeration<String> getHeaders(String name) {
            return HttpHeaders.ACCEPT.equalsIgnoreCase(name)
                ? Collections.enumeration(Collections.singletonList(accept)) : super.getHeaders(name);
        }

        @Override
        public Enumeration<String> getHeaderNames() {
            var names = Collections.list(super.getHeaderNames());
            if (names.stream().noneMatch(HttpHeaders.ACCEPT::equalsIgnoreCase)) {
                names.add(HttpHeaders.ACCEPT);
            }
            return Collections.enumeration(names);
        }
    }
}
