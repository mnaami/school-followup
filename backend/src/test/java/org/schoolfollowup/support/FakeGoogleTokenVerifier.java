package org.schoolfollowup.support;

import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.schoolfollowup.auth.domain.GoogleIdentity;
import org.schoolfollowup.auth.domain.GoogleTokenVerifier;
import org.schoolfollowup.common.api.BadRequestException;

/** Test double: a test registers a token string and the identity it stands for. */
public class FakeGoogleTokenVerifier implements GoogleTokenVerifier {

    private final Map<String, GoogleIdentity> identities = new ConcurrentHashMap<>();

    public void register(String token, GoogleIdentity identity) {
        identities.put(token, identity);
    }

    @Override
    public GoogleIdentity verify(String idToken) {
        GoogleIdentity identity = identities.get(idToken);
        if (identity == null) {
            throw new BadRequestException("Invalid Google ID token");
        }
        return identity;
    }
}
