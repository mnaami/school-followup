package org.schoolfollowup.auth.infra;

import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;

/** {@code app.google.client-ids}: OAuth client IDs whose ID tokens are accepted; empty disables Google sign-in. */
@ConfigurationProperties("app.google")
public record GoogleProperties(List<String> clientIds) {

    public GoogleProperties {
        clientIds = clientIds == null ? List.of() : clientIds.stream().filter(s -> s != null && !s.isBlank()).toList();
    }
}
