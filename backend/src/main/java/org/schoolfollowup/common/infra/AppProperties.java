package org.schoolfollowup.common.infra;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties("app")
public record AppProperties(String publicUrl) {

    public AppProperties {
        if (publicUrl == null || publicUrl.isBlank()) {
            publicUrl = "http://localhost:5173";
        }
        publicUrl = publicUrl.replaceAll("/+$", "");
    }
}
