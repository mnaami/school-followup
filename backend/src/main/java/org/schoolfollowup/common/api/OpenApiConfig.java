package org.schoolfollowup.common.api;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.Operation;
import io.swagger.v3.oas.models.PathItem;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.headers.Header;
import io.swagger.v3.oas.models.media.Content;
import io.swagger.v3.oas.models.media.MediaType;
import io.swagger.v3.oas.models.media.Schema;
import io.swagger.v3.oas.models.responses.ApiResponse;
import io.swagger.v3.oas.models.responses.ApiResponses;
import java.lang.reflect.RecordComponent;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;
import org.jspecify.annotations.Nullable;
import org.schoolfollowup.tenancy.domain.Role;
import org.springdoc.core.customizers.OpenApiCustomizer;
import org.springframework.beans.factory.config.BeanDefinition;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.ClassPathScanningCandidateComponentProvider;
import org.springframework.core.type.filter.AssignableTypeFilter;

/**
 * Shapes the OpenAPI contract the Flutter client is generated from:
 * <ul>
 *   <li>every record property is {@code required} unless its component is annotated {@link Nullable}
 *       (those also get {@code "null"} added to their type);</li>
 *   <li>the problem+json error shapes are named schemas ({@code Problem}, {@code ValidationProblem}) and every
 *       operation documents its error responses with them;</li>
 *   <li>the document has an {@code info} block (OpenAPI requires it; the client generator validates it);</li>
 *   <li>public operations carry an empty security requirement.</li>
 * </ul>
 */
@Configuration
class OpenApiConfig {

    private static final String PROBLEM_JSON = "application/problem+json";
    private static final Set<String> PUBLIC_OPERATIONS = Set.of("register", "login", "googleSignIn", "refreshToken",
        "logout", "forgotPassword", "resetPassword", "getQuranStructure", "previewInvitation");
    /** Operations behind RateLimitFilter (or a service-level limit): they may answer 429 with Retry-After. */
    private static final Set<String> RATE_LIMITED_OPERATIONS = Set.of("register", "login", "forgotPassword",
        "requestEmailVerification", "createInvitation", "addStudentParent");

    @Bean
    OpenApiCustomizer contractCustomizer() {
        return this::customize;
    }

    private void customize(OpenAPI api) {
        api.setInfo(new Info().title("School Follow-up API").version("v1"));
        Map<String, Class<?>> records = scanRecords();
        Map<String, Schema> schemas = api.getComponents().getSchemas();
        schemas.forEach((name, schema) -> {
            Class<?> type = records.get(name);
            if (type != null) {
                applyRequired(type, schema);
            }
        });
        hoistRoleEnum(schemas);
        schemas.put("Problem", problem(false));
        schemas.put("ValidationProblem", problem(true));
        api.getPaths().forEach((path, item) -> item.readOperationsMap()
            .forEach((method, op) -> documentErrors(path, method, op)));
    }

    /**
     * The role list appears in several DTOs; as an inline enum the client generator emits one clashing enum class per
     * DTO, so it is published once as the named {@code Role} schema and referenced.
     */
    @SuppressWarnings({"rawtypes", "unchecked"})
    private static void hoistRoleEnum(Map<String, Schema> schemas) {
        List<String> names = Arrays.stream(Role.values()).map(Enum::name).toList();
        Schema role = new Schema<String>().types(Set.of("string"));
        role.setEnum(names);
        for (Schema<?> schema : new ArrayList<Schema>(schemas.values())) {
            if (schema.getProperties() == null) {
                continue;
            }
            for (Object prop : schema.getProperties().values()) {
                Schema<?> p = (Schema<?>) prop;
                if (p.getItems() != null && names.equals(p.getItems().getEnum())) {
                    p.setItems(new Schema<>().$ref("#/components/schemas/Role"));
                }
            }
        }
        schemas.put("Role", role);
    }

    private static void applyRequired(Class<?> type, Schema<?> schema) {
        Map<String, Schema> props = schema.getProperties();
        if (props == null) {
            return;
        }
        List<String> required = new ArrayList<>();
        for (RecordComponent c : type.getRecordComponents()) {
            Schema<?> prop = props.get(c.getName());
            if (prop == null) {
                continue;
            }
            if (isNullable(c)) {
                markNullable(prop);
            } else {
                required.add(c.getName());
            }
        }
        schema.setRequired(required.isEmpty() ? null : required);
    }

    private static boolean isNullable(RecordComponent c) {
        return c.isAnnotationPresent(Nullable.class)
            || Arrays.stream(c.getAnnotatedType().getAnnotations()).anyMatch(a -> a.annotationType() == Nullable.class);
    }

    /** OpenAPI 3.1: widen the type to include {@code null}; a bare {@code $ref} stays as is (just not required). */
    private static void markNullable(Schema<?> prop) {
        if (prop.get$ref() != null || prop.getTypes() == null) {
            return;
        }
        Set<String> types = new TreeSet<>(prop.getTypes());
        types.add("null");
        prop.setTypes(types);
    }

    private static Map<String, Class<?>> scanRecords() {
        var scanner = new ClassPathScanningCandidateComponentProvider(false) {
            @Override
            protected boolean isCandidateComponent(
                    org.springframework.beans.factory.annotation.AnnotatedBeanDefinition definition) {
                return true;
            }
        };
        scanner.addIncludeFilter(new AssignableTypeFilter(Record.class));
        Map<String, Class<?>> found = new HashMap<>();
        for (BeanDefinition bd : scanner.findCandidateComponents("org.schoolfollowup")) {
            try {
                Class<?> c = Class.forName(bd.getBeanClassName());
                if (c.isRecord()) {
                    found.putIfAbsent(c.getSimpleName(), c);
                }
            } catch (ClassNotFoundException e) {
                throw new IllegalStateException(e);
            }
        }
        return found;
    }

    @SuppressWarnings({"rawtypes", "unchecked"})
    private static Schema<?> problem(boolean withErrors) {
        Schema<?> s = new Schema<>();
        s.setTypes(Set.of("object"));
        s.addProperty("type", new Schema<>().types(new TreeSet<>(Set.of("string", "null"))).format("uri"));
        s.addProperty("title", new Schema<>().types(Set.of("string")));
        s.addProperty("status", new Schema<>().types(Set.of("integer")).format("int32"));
        s.addProperty("detail", new Schema<>().types(Set.of("string")));
        s.addProperty("instance", new Schema<>().types(new TreeSet<>(Set.of("string", "null"))).format("uri"));
        List<String> required = new ArrayList<>(List.of("title", "status", "detail"));
        if (withErrors) {
            Schema errors = new Schema<>().types(Set.of("object"));
            errors.setAdditionalProperties(new Schema<>().types(Set.of("string")));
            errors.setDescription("Field name (or object name for class-level rules) to message");
            s.addProperty("errors", errors);
            required.add("errors");
        }
        s.setRequired(required);
        s.setDescription(withErrors ? "400 body of a failed bean validation" : "RFC 9457 problem details");
        return s;
    }

    private static void documentErrors(String path, PathItem.HttpMethod method, Operation op) {
        boolean isPublic = PUBLIC_OPERATIONS.contains(op.getOperationId());
        if (isPublic) {
            op.setSecurity(List.of());
        }
        boolean tenant = path.contains("{iid}");
        ApiResponses responses = op.getResponses();
        problemResponse(responses, "400", "Invalid request", "ValidationProblem");
        if (!isPublic) {
            problemResponse(responses, "401", "Authentication required", "Problem");
        }
        if (tenant) {
            problemResponse(responses, "403", "Not allowed for this role", "Problem");
        }
        if (path.contains("{")) {
            problemResponse(responses, "404", "Not found", "Problem");
        }
        if (method != PathItem.HttpMethod.GET) {
            problemResponse(responses, "409", "Conflict", "Problem");
        }
        if ("putSession".equals(op.getOperationId())) {
            problemResponse(responses, "410", "The session was deleted", "Problem");
        }
        if (RATE_LIMITED_OPERATIONS.contains(op.getOperationId())) {
            problemResponse(responses, "429", "Too many requests; the Retry-After header gives the seconds to wait",
                "Problem");
            responses.get("429").addHeaderObject("Retry-After", new Header()
                .description("Seconds until a request is allowed again")
                .schema(new Schema<>().types(Set.of("integer")).format("int64")));
        }
    }

    @SuppressWarnings({"rawtypes", "unchecked"})
    private static void problemResponse(ApiResponses responses, String code, String description, String schema) {
        if (responses.containsKey(code)) {
            return;
        }
        var media = new MediaType().schema(new Schema<>().$ref("#/components/schemas/" + schema));
        responses.addApiResponse(code,
            new ApiResponse().description(description).content(new Content().addMediaType(PROBLEM_JSON, media)));
    }
}
