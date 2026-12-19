package org.schoolfollowup;

import org.schoolfollowup.support.CapturingMailer;
import org.schoolfollowup.support.FakeGoogleTokenVerifier;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.testcontainers.postgresql.PostgreSQLContainer;
import org.testcontainers.utility.DockerImageName;

@TestConfiguration(proxyBeanMethods = false)
public class TestcontainersConfiguration {

	@Bean
	@ServiceConnection
	PostgreSQLContainer postgresContainer() {
		return new PostgreSQLContainer(DockerImageName.parse("postgres:17-alpine"));
	}

	@Bean
	@Primary
	CapturingMailer capturingMailer() {
		return new CapturingMailer();
	}

	@Bean
	@Primary
	FakeGoogleTokenVerifier fakeGoogleTokenVerifier() {
		return new FakeGoogleTokenVerifier();
	}

}
