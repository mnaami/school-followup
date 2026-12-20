FROM eclipse-temurin:25-jdk AS build
WORKDIR /workspace
COPY gradlew settings.gradle.kts build.gradle.kts ./
COPY gradle gradle
RUN ./gradlew --no-daemon dependencies > /dev/null 2>&1 || true
COPY src src
# After the dependency layer, so a new release does not invalidate it. Reported by /actuator/info as
# build.version and build.commit.
ARG APP_VERSION=0.0.0-dev
ARG GIT_COMMIT=unknown
RUN APP_VERSION=${APP_VERSION} GIT_COMMIT=${GIT_COMMIT} ./gradlew --no-daemon bootJar -x test

FROM eclipse-temurin:25-jre
RUN groupadd --system --gid 10001 app && useradd --system --uid 10001 --gid app --no-create-home --shell /usr/sbin/nologin app
WORKDIR /app
COPY --from=build --chown=app:app /workspace/build/libs/*.jar app.jar
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=70", "-jar", "app.jar"]
