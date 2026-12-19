package org.schoolfollowup.auth.api;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.schoolfollowup.auth.api.AuthDtos.ForgotPasswordRequest;
import org.schoolfollowup.auth.api.AuthDtos.GoogleSignInRequest;
import org.schoolfollowup.auth.api.AuthDtos.LoginRequest;
import org.schoolfollowup.auth.api.AuthDtos.RefreshRequest;
import org.schoolfollowup.auth.api.AuthDtos.RegisterRequest;
import org.schoolfollowup.auth.api.AuthDtos.ResetPasswordRequest;
import org.schoolfollowup.auth.api.AuthDtos.TokenPair;
import org.schoolfollowup.auth.api.AuthDtos.TokenRequest;
import org.schoolfollowup.auth.domain.AuthService;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "auth")
@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {

    private final AuthService auth;
    private final CurrentUser currentUser;

    public AuthController(AuthService auth, CurrentUser currentUser) {
        this.auth = auth;
        this.currentUser = currentUser;
    }

    @Operation(operationId = "register")
    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public TokenPair register(@Valid @RequestBody RegisterRequest request) {
        return auth.register(request.email(), request.password(), request.displayName());
    }

    @Operation(operationId = "login")
    @PostMapping("/login")
    public TokenPair login(@Valid @RequestBody LoginRequest request) {
        return auth.login(request.email(), request.password());
    }

    @Operation(operationId = "googleSignIn")
    @PostMapping("/google")
    public TokenPair google(@Valid @RequestBody GoogleSignInRequest request) {
        return auth.googleSignIn(request.idToken());
    }

    @Operation(operationId = "refreshToken")
    @PostMapping("/refresh")
    public TokenPair refresh(@Valid @RequestBody RefreshRequest request) {
        return auth.refresh(request.refreshToken());
    }

    @Operation(operationId = "logout")
    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(@Valid @RequestBody RefreshRequest request) {
        auth.logout(request.refreshToken());
    }

    @Operation(operationId = "requestEmailVerification")
    @PostMapping("/email/verify/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestEmailVerification() {
        auth.requestEmailVerification(currentUser.id());
    }

    @Operation(operationId = "verifyEmail")
    @PostMapping("/email/verify")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void verifyEmail(@Valid @RequestBody TokenRequest request) {
        auth.verifyEmail(currentUser.id(), request.token());
    }

    @Operation(operationId = "forgotPassword")
    @PostMapping("/password/forgot")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void forgotPassword(@Valid @RequestBody ForgotPasswordRequest request) {
        auth.forgotPassword(request.email());
    }

    @Operation(operationId = "resetPassword")
    @PostMapping("/password/reset")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resetPassword(@Valid @RequestBody ResetPasswordRequest request) {
        auth.resetPassword(request.token(), request.newPassword());
    }
}
