package org.schoolfollowup.auth.domain;

/** What a verified Google ID token says about the signed-in person. */
public record GoogleIdentity(String sub, String email, boolean emailVerified, String name) {}
