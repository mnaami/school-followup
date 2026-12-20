package org.schoolfollowup.common.api;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.springframework.http.InvalidMediaTypeException;
import org.springframework.http.MediaType;

class AcceptHeaderNormalizerTest {

    private static final String PROMETHEUS_3 = PrometheusAcceptHeaderIT.PROMETHEUS_3_ACCEPT;

    /** The root cause, pinned: if Spring ever accepts this again, the filter can go. */
    @Test
    void springRejectsTheRawPrometheus3Header() {
        assertThatThrownBy(() -> MediaType.parseMediaTypes(PROMETHEUS_3))
            .isInstanceOf(InvalidMediaTypeException.class);
    }

    @Test
    void duplicateParametersAreDroppedAndEveryRangeKept() {
        String normalized = AcceptHeaderNormalizer.normalize(PROMETHEUS_3);

        assertThat(normalized).isEqualTo(
            "application/openmetrics-text;version=1.0.0;escaping=allow-utf-8;q=0.6,"
                + "application/openmetrics-text;version=0.0.1;escaping=allow-utf-8;q=0.5,"
                + "text/plain;version=1.0.0;escaping=allow-utf-8;q=0.4,"
                + "text/plain;version=0.0.4;escaping=allow-utf-8;q=0.3,*/*;q=0.2");
        assertThat(MediaType.parseMediaTypes(normalized)).hasSize(5);
    }

    @Test
    void duplicateNamesAreMatchedIgnoringCase() {
        assertThat(AcceptHeaderNormalizer.normalize("text/plain;Escaping=a;escaping=b"))
            .isEqualTo("text/plain;Escaping=a");
    }

    @Test
    void validHeaderIsReturnedUnchanged() {
        String header = "application/openmetrics-text;version=1.0.0;escaping=allow-utf-8;q=0.6,"
            + "text/plain;version=0.0.4;q=0.3,*/*;q=0.2";
        assertThat(AcceptHeaderNormalizer.normalize(header)).isSameAs(header);
    }

    @Test
    void unparseableRangesAreDroppedAndValidOnesKept() {
        assertThat(AcceptHeaderNormalizer.normalize("text/plain;q=0.4,not a type;;;,@@@/,*/*;q=0.1"))
            .isEqualTo("text/plain;q=0.4,*/*;q=0.1");
    }

    @Test
    void garbageFallsBackToAnything() {
        for (String garbage : new String[] {"@@@", ";;;", ",,,", "text/", "\"unterminated", "a/b;=x;q"}) {
            assertThat(AcceptHeaderNormalizer.normalize(garbage)).as(garbage).isEqualTo("*/*");
        }
    }

    @Test
    void missingOrEmptyHeaderBecomesAnything() {
        assertThat(AcceptHeaderNormalizer.normalize(null)).isEqualTo("*/*");
        assertThat(AcceptHeaderNormalizer.normalize("")).isEqualTo("*/*");
        assertThat(AcceptHeaderNormalizer.normalize("   ")).isEqualTo("*/*");
    }

    @Test
    void quotedParameterValuesAreKeptIntact() {
        assertThat(AcceptHeaderNormalizer.normalize("text/plain;a=\"x;y,z\";a=1;q=0.5"))
            .isEqualTo("text/plain;a=\"x;y,z\";q=0.5");
    }
}
