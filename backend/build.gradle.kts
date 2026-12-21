plugins {
	java
	id("org.springframework.boot") version "4.2.1"
	id("io.spring.dependency-management") version "1.1.7"
}

group = "org.schoolfollowup"
// Release version: CI passes the git tag vX.Y.Z as APP_VERSION=X.Y.Z (build.version in /actuator/info).
version = providers.environmentVariable("APP_VERSION").getOrElse("0.0.0-dev")

java {
	toolchain {
		languageVersion = JavaLanguageVersion.of(25)
	}
}

springBoot {
	// META-INF/build-info.properties, served by /actuator/info: build.version (the release version, which the
	// deploy compares with the image tag) and build.commit (short sha). No build time: the output stays reproducible.
	buildInfo {
		excludes.set(setOf("time"))
		properties {
			additional.set(mapOf("commit" to providers.environmentVariable("GIT_COMMIT").getOrElse("unknown")))
		}
	}
}

repositories {
	mavenCentral()
}

dependencies {
	implementation("org.springframework.boot:spring-boot-starter-actuator")
	implementation("io.micrometer:micrometer-registry-prometheus")
	implementation("org.springframework.boot:spring-boot-starter-data-jpa")
	implementation("org.springframework.boot:spring-boot-starter-liquibase")
	implementation("org.springframework.boot:spring-boot-starter-mail")
	implementation("org.springframework.boot:spring-boot-starter-oauth2-resource-server")
	implementation("org.springframework.boot:spring-boot-starter-security")
	implementation("org.springframework.boot:spring-boot-starter-validation")
	implementation("org.springframework.boot:spring-boot-starter-webmvc")
	implementation("org.springdoc:springdoc-openapi-starter-webmvc-ui:3.3.0")
	implementation("com.bucket4j:bucket4j_jdk17-core:8.23.0")
	implementation("com.github.ben-manes.caffeine:caffeine")
	implementation("com.batoulapps.adhan:adhan:1.2.1")
	implementation("com.google.firebase:firebase-admin:9.12.0") {
		// Only Cloud Messaging is used; these drag in large, unused client stacks.
		exclude(group = "com.google.cloud", module = "google-cloud-firestore")
		exclude(group = "com.google.cloud", module = "google-cloud-storage")
	}
	runtimeOnly("org.postgresql:postgresql")
	testImplementation("org.springframework.boot:spring-boot-starter-actuator-test")
	testImplementation("org.springframework.boot:spring-boot-starter-data-jpa-test")
	testImplementation("org.springframework.boot:spring-boot-starter-liquibase-test")
	testImplementation("org.springframework.boot:spring-boot-starter-mail-test")
	testImplementation("org.springframework.boot:spring-boot-starter-security-test")
	testImplementation("org.springframework.boot:spring-boot-starter-validation-test")
	testImplementation("org.springframework.boot:spring-boot-starter-webmvc-test")
	testImplementation("org.springframework.boot:spring-boot-testcontainers")
	testImplementation("org.testcontainers:testcontainers-junit-jupiter")
	testImplementation("org.testcontainers:testcontainers-postgresql")
	testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

tasks.withType<Test> {
	useJUnitPlatform()
}
