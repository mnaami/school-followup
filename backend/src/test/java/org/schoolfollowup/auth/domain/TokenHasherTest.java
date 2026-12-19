package org.schoolfollowup.auth.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class TokenHasherTest {

    @Test
    void tokensAreUrlSafeUnpaddedAndUnique() {
        String a = TokenHasher.newToken();
        String b = TokenHasher.newToken();
        assertThat(a).isNotEqualTo(b).hasSize(43).matches("[A-Za-z0-9_-]+");
    }

    @Test
    void hashIsKnownSha256Hex() {
        assertThat(TokenHasher.hash("abc"))
            .isEqualTo("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad");
    }
}
