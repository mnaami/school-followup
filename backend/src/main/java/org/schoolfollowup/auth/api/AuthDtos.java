package org.schoolfollowup.auth.api;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import org.schoolfollowup.common.domain.EmailFormat;

public final class AuthDtos {

    private AuthDtos() {}

    public record RegisterRequest(
        @NotBlank @Size(max = EmailFormat.MAX_LENGTH) @Pattern(regexp = EmailFormat.REGEX, message = "must be a valid email") String email,
        @NotBlank @Size(min = 8, max = 72) String password,
        @NotBlank @Size(max = 200) String displayName) {}

    public record LoginRequest(@NotBlank String email, @NotBlank String password) {}

    public record RefreshRequest(@NotBlank String refreshToken) {}

    public record GoogleSignInRequest(@NotBlank String idToken) {}

    public record TokenRequest(@NotBlank String token) {}

    public record ForgotPasswordRequest(@NotBlank String email) {}

    public record ResetPasswordRequest(@NotBlank String token, @NotBlank String newPassword) {}

    public record TokenPair(String accessToken, String refreshToken, long expiresIn) {}
}
