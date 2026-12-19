package org.schoolfollowup.auth.domain;

public interface GoogleTokenVerifier {

    /** @throws org.schoolfollowup.common.api.BadRequestException when the token is invalid or Google sign-in is not configured */
    GoogleIdentity verify(String idToken);
}
