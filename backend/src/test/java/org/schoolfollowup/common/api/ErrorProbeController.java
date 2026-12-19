package org.schoolfollowup.common.api;

import io.swagger.v3.oas.annotations.Hidden;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** Test-only controller that throws, to exercise {@link ApiExceptionHandler}. */
/** Hidden from OpenAPI: it must not leak into the committed contract. */
@Hidden
@RestController
@RequestMapping("/test-errors")
class ErrorProbeController {

    @GetMapping("/bad-request")
    String badRequest() {
        throw new BadRequestException("name is required");
    }

    @GetMapping("/conflict")
    String conflict() {
        throw new ConflictException("already exists");
    }

    @GetMapping("/illegal-argument")
    String illegalArgument() {
        throw new IllegalArgumentException("secret internal detail");
    }
}
