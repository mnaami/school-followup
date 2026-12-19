# Milestone 2 — Auth and Tenancy Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** People can sign up and sign in (email/password or Google), create an institution, invite teachers and admins, and manage classes, students and enrollments. Every tenant endpoint is proven to be isolated per institution.

**Architecture:** This milestone adds four feature packages (`auth`, `tenancy`, `roster`, plus shared pieces in `common`) to the existing Spring Boot monolith. The backend issues its own HS256 access JWTs through Spring Security's resource server. Refresh tokens are opaque random strings, stored hashed and rotated on every use. Every tenant route sits under `/api/v1/institutions/{iid}/…`, and one `TenantAccess` component resolves the caller's membership on each request. A foreign or unknown ID always answers 404.

**Tech Stack:** Spring Security 7 (`spring-boot-starter-security`, `spring-boot-starter-oauth2-resource-server`, Nimbus JOSE), `spring-boot-starter-mail` (Mailpit in dev), Spring Data JPA, Liquibase changelogs (Flyway until Task 6b), JUnit 5, AssertJ, Testcontainers.

**Spec:** `docs/superpowers/specs/2026-12-18-school-followup-design.md` (sections 2, 4, 5.2, 5.3, 6, 8, 9, 10).

## Global Constraints

- Everything from the Milestone 1 plan still holds: package root `org.schoolfollowup`, feature packages `<feature>.{api,domain,infra}`, API base `/api/v1`, and the git rules (`feat/…` branches, no AI attribution, small Conventional Commits).
- IDs: UUID v7, generated in application code by `common.domain.UuidV7.next()`.
- Times: `timestamptz` ↔ `Instant`. Dates: `LocalDate` in the institution's timezone (default `Africa/Algiers`). All "now" comes from an injected `java.time.Clock` bean.
- Errors are problem responses (`application/problem+json`): 400 `BadRequestException`, 401 `UnauthorizedException` (new, Task 2), 403 Spring's `AccessDeniedException` (handler added in Task 5, using its message as detail), 404 `NotFoundException`, 409 `ConflictException` (new, Task 1). Spring Security's own 401 is a problem too (Task 1). A raw `IllegalArgumentException` stays a 500. Controllers translate input errors into `BadRequestException`.
- Tenant access: a caller without an ACTIVE membership in `{iid}`, or a resource that belongs to another institution, gives **404, never 403**. 403 is only for a member who lacks the role (for example a teacher calling an admin-only endpoint).
- Tokens: access JWT 15 minutes, `sub` = user ID, nothing else about the user. Refresh token 30 days, rotated on every use, stored as a SHA-256 hash.
- Passwords: `PasswordEncoderFactories.createDelegatingPasswordEncoder()` (BCrypt). Minimum 8 characters.
- Emails are stored trimmed and lower-cased; uniqueness is on that form.
- Single-use tokens (email verification, password reset, invitations): 32 random bytes from `SecureRandom`, base64url without padding; only the SHA-256 hash is stored.
- Config properties (`app.*`, bound to records with `@ConfigurationProperties`):
  - `app.jwt.secret`: at least 32 bytes; dev default in `application.yml`, overridden by env `APP_JWT_SECRET`.
  - `app.public-url`: base URL used in email links; default `http://localhost:8080`.
  - `app.google.client-ids`: list, empty by default (Google sign-in then answers 400 "Google sign-in is not configured").
- Out of scope for this milestone: parents, `parent_student`, PARENT invitations and `/me/children` (Milestone 5); device tokens (Milestone 5); rate limits (Milestone 7); sessions, subjects, rating scales, baseline and the riwaya-change block (Milestone 3).

## Review Focus

1. **Cross-tenant IDs.** A user of institution A passing B's `iid`, or A's `iid` with B's class, student or member ID, gets 404 on every tenant endpoint, reads and writes alike. *(Task 9 suite; Tasks 5–8 own the checks.)*
2. **Email case and spacing.** Registering `Ali@Mail.com ` then logging in with `ali@mail.com` works; registering the same address twice in another case gives 409. *(Task 2)*
3. **Refresh token reuse.** Using a refresh token a second time (after it was rotated) fails with 401 and revokes every refresh token of that user, so a stolen token can't be used in parallel. *(Task 2)*
4. **Last admin.** An admin can't remove the ADMIN role from, or disable, the last active admin of an institution (400), so no institution is left unmanageable. *(Task 5)*
5. **Moving a student.** Moving into the class they are already in, or into an archived class, gives 400; a successful move leaves exactly one open enrollment. *(Task 8)*

---

### Task 1: Identity schema, JWT and security baseline

**Files:**
- Modify: `backend/build.gradle.kts`, `backend/src/main/resources/application.yml`, `docker-compose.yml` (backend env `SPRING_MAIL_HOST: mailpit`, `APP_JWT_SECRET`)
- Create: `backend/src/main/resources/db/migration/V3__identity.sql`
- Create: `common/domain/UuidV7.java`, `common/api/ConflictException.java` (+ handler method → 409), `common/infra/ClockConfig.java`
- Create: `auth/domain/AppUser.java`, `auth/infra/AppUserRepository.java`
- Create: `auth/infra/JwtProperties.java`, `auth/infra/JwtService.java`, `auth/infra/SecurityConfig.java`, `auth/api/CurrentUser.java`, `auth/api/MeController.java`, `auth/api/MeDto.java`
- Test: `common/domain/UuidV7Test.java`, `auth/infra/JwtServiceTest.java`, `auth/api/MeControllerIT.java`, and a shared helper `src/test/java/org/schoolfollowup/support/Api.java`

**Interfaces:**
- Produces:
  - `UuidV7.next(): UUID` (version nibble 7, variant 2, time-ordered to the millisecond).
  - `JwtService.issueAccessToken(UUID userId): String` and the `JwtDecoder` bean used by the resource server.
  - `CurrentUser.id(): UUID`: reads `sub` from the current `JwtAuthenticationToken`; it is a small `@Component`.
  - `AppUser` entity, table `app_user`, fields exactly as spec §5.2 (`id, email, emailVerified, passwordHash, googleSub, displayName, phone, locale, platformAdmin, createdAt`).
  - `AppUserRepository.findByEmail(String)`, `findByGoogleSub(String)`.
  - Test helper `Api` (built from `@LocalServerPort`): `get/post/put/delete(path, token, jsonBody?) → HttpResponse<String>`, plus `json(response): JsonNode`. Later ITs use it instead of hand-written `HttpClient` code.
- `V3__identity.sql` creates `app_user`, `refresh_token (id, user_id FK, token_hash UNIQUE, expires_at, revoked_at, device_label, created_at)` and `user_token (id, user_id FK, purpose CHECK IN ('VERIFY_EMAIL','RESET_PASSWORD'), token_hash UNIQUE, expires_at, used_at, created_at)`. `app_user.email` and `google_sub` are UNIQUE nullable.

- [ ] **Step 1: Add dependencies:** `spring-boot-starter-security`, `spring-boot-starter-oauth2-resource-server`, `spring-boot-starter-mail`, and their test starters (`spring-boot-starter-security-test`). Check the exact Boot 4.2 artifact names on Maven Central.
- [ ] **Step 2: Write failing tests.**
  - `UuidV7Test.versionAndVariant`: `next().version() == 7`, `variant() == 2`.
  - `UuidV7Test.orderedAcrossMilliseconds`: two IDs generated 2 ms apart compare `<` as unsigned (use their string form).
  - `JwtServiceTest.roundTrip`: a token issued for user U decodes with `sub == U` and `exp - iat == 900` seconds.
  - `JwtServiceTest.rejectsTamperedToken`: changing one character of the signature makes decoding throw.
  - `MeControllerIT.meWithToken`: insert an `AppUser` through the repository, call `GET /api/v1/me` with a token from `JwtService` → 200, body has `id`, `email`, `displayName`, `emailVerified`, `platformAdmin`.
  - `MeControllerIT.meWithoutToken`: → 401, `Content-Type` is `application/problem+json`.
  - `MeControllerIT.quranStillPublic`: `GET /api/v1/quran/WARSH/structure` without a token → 200.
- [ ] **Step 3: Implement.** `SecurityConfig`:
  - stateless, CSRF off;
  - permit `/api/v1/auth/**`, `GET /api/v1/quran/**`, `GET /api/v1/invitations/*`, `/swagger-ui/**`, `/v3/api-docs/**` and `/actuator/health`; everything else authenticated;
  - a JSON problem `AuthenticationEntryPoint` (401) and `AccessDeniedHandler` (403);
  - an OpenAPI `bearerAuth` security scheme so Swagger UI can send tokens.

  `JwtService` uses `NimbusJwtEncoder`/`NimbusJwtDecoder` with an HS256 `SecretKeySpec` and the injected `Clock`.
- [ ] **Step 4: Run** `./gradlew test`. Expected: all green, including the 50 Milestone 1 tests.
- [ ] **Step 5: Commit** `feat(auth): add user schema, JWT issuing and security baseline`.

### Task 2: Register, login, refresh, logout

**Files:**
- Create: `common/api/UnauthorizedException.java` (+ handler method → 401), `auth/domain/RefreshToken.java`, `auth/infra/RefreshTokenRepository.java`, `auth/domain/AuthService.java`, `auth/domain/TokenHasher.java` (SHA-256 + random token), `auth/api/AuthController.java`, `auth/api/AuthDtos.java` (records)
- Test: `auth/api/AuthFlowIT.java`, `auth/domain/TokenHasherTest.java`, helper `support/TestUsers.java`

**Interfaces:**
- Consumes: `AppUser`, `JwtService`, `UuidV7`, `Clock`, `Api`.
- Produces:
  - `POST /api/v1/auth/register {email, password, displayName}` → 201 `TokenPair`.
  - `POST /api/v1/auth/login {email, password}` → 200 `TokenPair`. A wrong password and an unknown email both give 401 with the same detail, "Invalid email or password".
  - `POST /api/v1/auth/refresh {refreshToken}` → 200 new `TokenPair`; the old token is revoked.
  - `POST /api/v1/auth/logout {refreshToken}` → 204; revokes it. An unknown token still gives 204.
  - `TokenPair(String accessToken, String refreshToken, long expiresIn)`, where `expiresIn = 900`.
  - `TokenHasher.newToken(): String`, `TokenHasher.hash(String): String` (hex SHA-256). Tasks 3 and 6 reuse both.
  - `TestUsers.register(Api api, String emailPrefix): TestUser(UUID id, String email, String accessToken, String refreshToken)`, making a unique email each time.
  - `AuthService.issueTokens(AppUser user): TokenPair` (public, reused by Task 4).

- [ ] **Step 1: Write failing tests in `AuthFlowIT`.**
  - `registerThenMe`: register → 201; `GET /me` with the access token shows the email lower-cased and `emailVerified == false`.
  - `emailNormalized`: register `"  Ali.X@Mail.COM "` → login with `"ali.x@mail.com"` → 200.
  - `duplicateEmailIsConflict`: registering the same email in different case → 409.
  - `invalidRegistration`: password of 7 characters, a blank display name, or an email without `@` → 400 each.
  - `wrongPasswordAndUnknownEmail`: both → 401 with an identical `detail`.
  - `refreshRotates`: refresh with R1 → 200 and gives R2 ≠ R1; refresh with R2 → 200.
  - `refreshReuseRevokesAll`: refresh R1 → R2; refresh R1 again → 401; then refresh R2 → 401.
  - `expiredRefreshRejected`: set the token's `expires_at` in the past through the repository → 401.
  - `logoutRevokes`: logout R1 → 204; refresh R1 → 401.
- [ ] **Step 2: Run** → FAIL (404s).
- [ ] **Step 3: Implement** `AuthService` (transactional). On register, a `VERIFY_EMAIL` token is *not* sent yet; Task 3 adds that. Bean Validation on the DTOs; map `MethodArgumentNotValidException` to the standard 400 problem (Boot does this when problem details are enabled; check it, and do not add a second handler).
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(auth): add email/password registration, login and refresh token rotation`.

### Task 3: Email verification and password reset

**Files:**
- Create: `common/infra/Mailer.java` (interface), `common/infra/SmtpMailer.java`, `auth/domain/UserToken.java`, `auth/infra/UserTokenRepository.java`, `auth/domain/AccountEmails.java` (builds the Arabic subject and body plus the link)
- Modify: `AuthService`, `AuthController`
- Test: `auth/api/EmailFlowsIT.java`, test bean `support/CapturingMailer.java` (`@Primary` in a `@TestConfiguration` that later ITs import too)

**Interfaces:**
- Produces:
  - `Mailer.send(String to, String subject, String textBody)`.
  - `CapturingMailer.lastTo(String email): Optional<Mail>` and `Mail(to, subject, body)`, plus `extractToken(String body): String`, which takes the `token=` query value from the link.
  - `POST /api/v1/auth/email/verify/request` (authenticated) → 202; sends a link `{public-url}/verify-email?token=…`, valid 48 hours.
  - `POST /api/v1/auth/email/verify {token}` → 204; sets `emailVerified = true`.
  - `POST /api/v1/auth/password/forgot {email}` → always 202, whether the email exists or not; sends `{public-url}/reset-password?token=…`, valid 1 hour.
  - `POST /api/v1/auth/password/reset {token, newPassword}` → 204; sets the password, marks the token used, and revokes all of the user's refresh tokens.
  - Register now also sends the verification email.
- An invalid, used or expired token gives 400 "Invalid or expired link".

- [ ] **Step 1: Failing tests in `EmailFlowsIT`.**
  - `registerSendsVerification`: after register, `CapturingMailer` has a mail to that address whose body contains `/verify-email?token=`.
  - `verifyEmail`: posting the token → 204; `GET /me` → `emailVerified == true`; posting the same token again → 400.
  - `forgotUnknownEmailStill202`: → 202 and no mail is captured for that address.
  - `resetPassword`: forgot → reset with the new password → 204; login with the old password → 401, with the new one → 200; the old refresh token → 401.
  - `expiredResetToken`: move `expires_at` into the past → 400.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Email text is Arabic; keep the strings in `AccountEmails`. `SmtpMailer` uses `JavaMailSender`. Set `spring.mail.host: ${SPRING_MAIL_HOST:localhost}` and `port: 1025`. A send failure is logged and must not fail the request (the user can ask again).
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(auth): add email verification and password reset by email link`.

### Task 4: Google sign-in

**Files:**
- Create: `auth/domain/GoogleIdentity.java` (record `sub, email, emailVerified, name`), `auth/domain/GoogleTokenVerifier.java` (interface), `auth/infra/NimbusGoogleTokenVerifier.java`, `auth/infra/GoogleProperties.java`
- Modify: `AuthService`, `AuthController`
- Test: `auth/api/GoogleSignInIT.java` (with a `@Primary` fake `GoogleTokenVerifier` that maps a token string to a `GoogleIdentity`), `auth/infra/NimbusGoogleTokenVerifierTest.java`

**Interfaces:**
- Produces:
  - `GoogleTokenVerifier.verify(String idToken): GoogleIdentity`. It throws `BadRequestException` for an invalid token, or for any token when no client IDs are configured.
  - `POST /api/v1/auth/google {idToken}` → 200 `TokenPair`.
- Rules, in this order:
  1. `emailVerified` is false → 400 "Google account email is not verified".
  2. A user with this `google_sub` exists → sign that user in.
  3. A user with this email exists → link `google_sub` to it and set `emailVerified = true`. **If that user's email was not verified before**, clear its `password_hash` and revoke its refresh tokens. That account could have been registered by someone else with a guessed email.
  4. Otherwise create a user (email, `emailVerified = true`, `google_sub`, `displayName = name`, or the part of the email before `@` when the name is blank).
- `NimbusGoogleTokenVerifier`:
  - JWKS `https://www.googleapis.com/oauth2/v3/certs`;
  - issuer `accounts.google.com` or `https://accounts.google.com`;
  - `aud` must be one of `app.google.client-ids`;
  - expiry checked with the `Clock`.

- [ ] **Step 1: Failing tests.**
  - `GoogleSignInIT.newUserCreated`, `.existingGoogleUserSignsIn` (same `id` both times), `.linksVerifiedPasswordAccount` (the password still works afterwards), `.linksUnverifiedAccountAndClearsPassword` (the old password login → 401, the old refresh → 401), `.unverifiedGoogleEmailRejected` (400).
  - `NimbusGoogleTokenVerifierTest`: build tokens signed with a local RSA key and a JWK source injected through the constructor. Wrong audience → `BadRequestException`; wrong issuer → `BadRequestException`; empty client-ID list → `BadRequestException`; a valid token → the identity's fields.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** The verifier takes a `JWKSource` in a package-private constructor for tests; the public Spring constructor builds the remote one.
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(auth): sign in with a verified Google ID token and link existing accounts`.

### Task 5: Institutions, memberships and TenantAccess

**Files:**
- Create: `V4__tenancy.sql` (`institution`, `membership`, `membership_role (membership_id, role CHECK IN ('ADMIN','TEACHER'))`, `invitation`; the invitation table is used in Task 6)
- Create: `tenancy/domain/{Institution, InstitutionKind, Membership, MembershipStatus, Role}.java`, `tenancy/infra/{InstitutionRepository, MembershipRepository}.java`, `tenancy/domain/{InstitutionService, TenantAccess, Caller}.java`, `tenancy/api/{InstitutionController, MemberController, TenancyDtos}.java`
- Test: `tenancy/api/InstitutionIT.java`, `tenancy/api/MemberIT.java`, helper `support/TestTenants.java`

**Interfaces:**
- Consumes: `CurrentUser`, `Riwaya` (Milestone 1), `ConflictException`, `Api`, `TestUsers`.
- Produces:
  - `TenantAccess.member(UUID iid): Caller`. It throws `NotFoundException("Institution not found")` when the caller has no ACTIVE membership; `platform_admin` gets no bypass in this milestone.
  - `TenantAccess.admin(UUID iid): Caller`: as above, then `AccessDeniedException` (403) without ADMIN.
  - `TenantAccess.teacher(UUID iid): Caller`: as above, needing ADMIN or TEACHER.
  - `Caller(UUID userId, UUID institutionId, Set<Role> roles)`.
  - Every later tenant controller calls one of these first.
  - `TestTenants.institution(Api api, TestUser admin): UUID`, which creates one through the API.
- Endpoints:
  - `POST /api/v1/institutions {name, kind, city?, timezone?, defaultRiwaya?, revisionIntervalDays?}` → 201. Defaults: `Africa/Algiers`, `WARSH`, `14`. The creator gets an ACTIVE membership with roles {ADMIN, TEACHER}.
  - `GET /api/v1/institutions` → only the caller's ACTIVE memberships, each `{id, name, kind, roles}`.
  - `GET /api/v1/institutions/{iid}` (member) and `PUT` (admin).
  - `GET /api/v1/institutions/{iid}/members` (member) → `[{membershipId, userId, displayName, email, roles, status}]`.
  - `PUT /api/v1/institutions/{iid}/members/{membershipId} {roles, status}` (admin). Roles must be non-empty.
- Validation (400):
  - `timezone` must parse with `ZoneId.of`;
  - `revisionIntervalDays` must be in 1..365;
  - the riwaya must be a known code;
  - `name` must not be blank.

- [ ] **Step 1: Failing tests.**
  - `InstitutionIT.createGivesAdminAndTeacher`: create → `GET /institutions` lists it with roles ADMIN and TEACHER.
  - `.defaultsApplied`: the response has `timezone == "Africa/Algiers"`, `defaultRiwaya == "WARSH"` and `revisionIntervalDays == 14`.
  - `.invalidTimezone400`.
  - `.nonMemberGets404` on GET and PUT.
  - `.teacherCannotUpdate403`: make a member with {TEACHER} only, through the repository.
  - `MemberIT.lastAdminProtected`: the only admin removes their own ADMIN role → 400; sets themselves DISABLED → 400.
  - `.disabledMemberLosesAccess`: an admin disables member M → M's `GET /institutions/{iid}` → 404, and the institution is gone from M's list.
  - `.foreignMembershipId404`: a membership ID from institution B, used under A's `iid` → 404.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.** Add an `AccessDeniedException` → 403 handler to `ApiExceptionHandler` (without it the catch-all turns it into a 500). Map `membership_role` with `@ElementCollection` of the `Role` enum. All repository lookups of tenant rows take `institutionId` (`findByIdAndInstitutionId`).
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(tenancy): add institutions, memberships and per-request tenant access checks`.

### Task 6: Teacher and admin invitations

**Files:**
- Create: `tenancy/domain/{Invitation, InvitationService, InvitationEmails}.java`, `tenancy/infra/InvitationRepository.java`, `tenancy/api/InvitationController.java`
- Test: `tenancy/api/InvitationIT.java`

**Interfaces:**
- Consumes: `TokenHasher`, `Mailer`, `CapturingMailer`, `TenantAccess`.
- Table `invitation (id, institution_id, email, intended CHECK IN ('TEACHER','ADMIN'), token_hash UNIQUE, expires_at, accepted_at, revoked_at, created_by, created_at)`, already created in V4 by Task 5. `student_ids` and PARENT come in Milestone 5.
- Endpoints:
  - `POST /api/v1/institutions/{iid}/invitations {email, role}` (admin) → 201 `{id, email, role, expiresAt}`. Valid 7 days. Sends `{public-url}/invitations/{token}`. Re-inviting an email that has a pending invitation revokes the old one.
  - `GET /api/v1/institutions/{iid}/invitations` (admin) → pending ones only.
  - `DELETE /api/v1/institutions/{iid}/invitations/{id}` (admin) → 204.
  - `GET /api/v1/invitations/{token}` (public) → `{institutionName, role, email}`; 404 if unknown, used, revoked or expired.
  - `POST /api/v1/invitations/{token}/accept` (authenticated) → 200 `{institutionId}`.
- Accept rules:
  - The caller's email must equal the invitation email (normalized). Otherwise 403 "This invitation was sent to another email address".
  - Accepting marks the caller's email verified, since the link proves it.
  - Adds the role to an existing membership, or creates one, and sets the status ACTIVE.
  - A used, revoked or expired invitation → 404.

- [ ] **Step 1: Failing tests.**
  - `InvitationIT.inviteAndAcceptAsNewUser`: the admin invites `t@x` as TEACHER; the mail is captured; `t@x` registers and accepts; `GET /institutions` for `t@x` shows roles [TEACHER].
  - `.acceptAddsRoleToExistingMember`: a TEACHER member invited as ADMIN → roles {ADMIN, TEACHER}.
  - `.wrongEmail403`.
  - `.acceptTwice404`.
  - `.expired404`.
  - `.revoked404`.
  - `.reinviteRevokesPrevious`: the first token → 404.
  - `.previewPublic`: preview without auth → 200 with `institutionName`.
  - `.teacherCannotInvite403`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(tenancy): invite teachers and admins by email link`.

### Task 6b: Switch database migrations from Flyway to Liquibase

Added 2026-12-19 at the user's request ("use Liquibase instead of Flyway"). It runs after Task 6 and before Task 7, so Task 7's roster schema is the first new changeset. No database has been deployed yet, so Flyway history is dropped rather than migrated.

**Files:**
- Modify: `backend/build.gradle.kts`: remove `spring-boot-starter-flyway`, `flyway-database-postgresql` and `spring-boot-starter-flyway-test`; add `spring-boot-starter-liquibase` (and its `-test` starter if Boot 4.2 has one; check Maven Central).
- Create: `backend/src/main/resources/db/changelog/db.changelog-master.yaml`, which includes, in order:
  1. `changes/001-quran-reference.sql`, the content of `V1__quran_reference.sql` as a Liquibase *formatted SQL* changeset;
  2. `changes/002-seed-quran-reference.yaml`, a `customChange` running `org.schoolfollowup.quran.infra.SeedQuranReferenceChange` (a `liquibase.change.custom.CustomTaskChange`, ported from `V2__SeedQuranReference`, same batched inserts and the same CSV loader);
  3. `changes/003-identity.sql`, from `V3__identity.sql`;
  4. `changes/004-tenancy.sql`, from `V4__tenancy.sql`.
- Delete: `backend/src/main/resources/db/migration/` and `backend/src/main/java/db/migration/`.
- Modify: `application.yml` (`spring.liquibase.change-log: classpath:db/changelog/db.changelog-master.yaml`); `QuranReferenceConsistencyCheck` failure message (it says "add a Flyway migration"); `docs/quran-data.md` "Changing the data"; spec §2, §4 and §5.1 mentions of Flyway; `README.md` if it mentions migrations.
- Test: `backend/src/test/java/org/schoolfollowup/common/infra/LiquibaseChangelogIT.java`

**Interfaces:**
- Produces: the changeset convention for every later schema change. One formatted-SQL file per change, `db/changelog/changes/NNN-<name>.sql`, starting with `--liquibase formatted sql` and one `--changeset school-followup:NNN-<name>` header, then appended to the master changelog. Changesets are never edited once committed; a correction is a new changeset.

- [ ] **Step 1: Write the failing test** `LiquibaseChangelogIT`:
  - `allChangesetsApplied`: `databasechangelog` has exactly the 4 changeset IDs, in order.
  - `noFlywayHistory`: the table `flyway_schema_history` does not exist.
- [ ] **Step 2: Run it.** Expected: FAIL (no `databasechangelog` table).
- [ ] **Step 3: Port** the migrations and the dependencies. Keep the SQL byte-for-byte except for the Liquibase header comments. The seed changeset must still produce exactly the rows `QuranSeedIT` and `QuranReferenceConsistencyCheck` expect.
- [ ] **Step 4: Run** `./gradlew test`. Expected: all green, with every existing test unchanged.
- [ ] **Step 5: Update the docs and the consistency-check message**, then commit `chore(db): replace Flyway with Liquibase changelogs`.

### Task 7: Classes and class teachers

**Files:**
- Create: `db/changelog/changes/005-roster.sql` plus its include in the master changelog (`class_group`, `class_teacher`, `student`, `enrollment`; students are used in Task 8). Partial unique indexes:
  - `class_group (institution_id, lower(name)) WHERE NOT archived`;
  - `enrollment (student_id) WHERE end_date IS NULL`.
- Create: `roster/domain/{ClassGroup, ClassService}.java`, `roster/infra/ClassGroupRepository.java`, `roster/api/{ClassController, ClassDtos}.java`
- Test: `roster/api/ClassIT.java`

**Interfaces:**
- Consumes: `TenantAccess`, `ConflictException`.
- Produces: `ClassService.requireActiveClass(UUID iid, UUID classId): ClassGroup` (404 if missing or foreign, 400 "Class is archived" if archived); Task 8 uses it.
- Endpoints (all under `/api/v1/institutions/{iid}`):
  - `GET /classes?archived=false` (member) → `[{id, name, subjectHint, archived, teacherIds, studentCount}]`. `studentCount` counts open enrollments.
  - `POST /classes {name, subjectHint?}` (admin) → 201. A duplicate name among non-archived classes, ignoring case, → 409.
  - `GET /classes/{cid}` (member), `PUT /classes/{cid} {name, subjectHint}` (admin).
  - `DELETE /classes/{cid}` (admin) → archives it. 400 "Class still has students" if it has open enrollments.
  - `PUT /classes/{cid}/teachers {userIds}` (admin) → replaces the set. Each user must be an ACTIVE member with the TEACHER role, otherwise 400.

- [ ] **Step 1: Failing tests.**
  - `ClassIT.crud`, `.duplicateNameConflict` ("قسم الأحد" vs "قسم الأحد " → 409 after trimming).
  - `.archivedNameReusable`.
  - `.assignTeachers`, `.assignNonTeacher400`, `.assignForeignUser400`.
  - `.teacherCanList`, `.teacherCannotCreate403`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement** (trim names). **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(roster): add classes and class teacher assignment`.

### Task 8: Students and enrollments

**Files:**
- Create: `roster/domain/{Student, Gender, Direction, TrackingUnit, Enrollment, StudentService}.java`, `roster/infra/{StudentRepository, EnrollmentRepository}.java`, `roster/api/{StudentController, StudentDtos}.java`
- Test: `roster/api/StudentIT.java`, `roster/domain/StudentServiceTest.java` (target validation only)

**Interfaces:**
- Consumes: `ClassService.requireActiveClass`, `QuranReference.structure(Riwaya)` (Milestone 1), `TenantAccess`, `Clock`, the institution timezone.
- Student fields are exactly as spec §5.3:
  - `gender` is `MALE|FEMALE`;
  - `direction` defaults to `BACKWARD`;
  - `trackingUnit` defaults to `SMALL`;
  - `riwaya` is nullable, and the effective riwaya is `student.riwaya ?? institution.defaultRiwaya`;
  - `target_from_idx` and `target_to_idx` are nullable.
- Enrollment semantics: a student is enrolled on day `d` when `start_date <= d` and (`end_date` is null or `d < end_date`). "Today" is `LocalDate.now(clock.withZone(institution.timezone))`.
- Endpoints (under `/api/v1/institutions/{iid}`):
  - `GET /students?classId=&active=true` (member) → `[{…student, effectiveRiwaya, classId}]`, where `classId` is the open enrollment's class or null.
  - `POST /students {…, classId?}` (admin or teacher) → 201; with `classId`, opens an enrollment starting today.
  - `GET /students/{sid}` (member), `PUT /students/{sid}` (admin or teacher).
  - `DELETE /students/{sid}` (admin or teacher) → `active = false` and closes the open enrollment with `end_date = today`.
  - `POST /students/{sid}/move-class {classId, date?}` (admin or teacher). Closes the open enrollment with `end_date = date` and opens a new one with `start_date = date` (default today). Errors: 400 if it's the same class, the class is archived, the student is inactive, or `date` is before the open enrollment's `start_date`.
  - `GET /students/{sid}/enrollments` (member) → history, oldest first.
- Target validation (400 "Invalid target range"):
  - both bounds or neither;
  - `1 <= from <= to <= ayahCount` of the effective riwaya.
  - Changing the riwaya or the institution's default riwaya is not re-validated in this milestone. Note it in the code as a Milestone 3 concern, alongside the riwaya-change block.

- [ ] **Step 1: Failing tests.**
  - `StudentServiceTest.targetValidation`: (null, null) ok; (1, 6214) ok for Warsh; (1, 6215) Warsh → 400; (1, 6236) Hafs ok; (10, 5) → 400; (5, null) → 400.
  - `StudentIT.createWithClass`: the student lists with that `classId`, and the class `studentCount == 1`.
  - `.effectiveRiwayaFallsBack`: `riwaya` null → `effectiveRiwaya == "WARSH"`; setting `HAFS` → `"HAFS"`.
  - `.moveClass`: enrollments history = 2, exactly one open, `GET` shows the new `classId`.
  - `.moveToSameClass400`, `.moveToArchivedClass400`, `.moveBeforeStart400`.
  - `.deactivateClosesEnrollment`: the student leaves `active=true` lists, and `GET` still works.
  - `.foreignClassId404`: creating with B's `classId` under A → 404.
  - `.archiveClassWithStudents400`: `DELETE /classes/{cid}` while a student is enrolled → 400; after the student moves out → 204 (owned here because students arrive in this task).
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(roster): add students, enrollments and class moves`.

### Task 9: Tenant isolation suite, framework errors and docs

**Files:**
- Test: `src/test/java/org/schoolfollowup/isolation/TenantIsolationIT.java`, `common/api/FrameworkErrorsIT.java`
- Modify: `README.md` (an auth/dev section: Mailpit UI at `http://localhost:8025`, required env `APP_JWT_SECRET` and `APP_GOOGLE_CLIENT_IDS`)

**Interfaces:**
- Consumes: everything above.

- [ ] **Step 1: Write `TenantIsolationIT`.**
  - In `@BeforeAll`, seed institutions A and B through the API. Each gets an admin, a class and a student; B also has a teacher membership.
  - Write a `@ParameterizedTest` over a table of every tenant endpoint added in Tasks 5–8. Each row is `(method, pathTemplate, body)`; templates use `{iid}`, `{cid}`, `{sid}`, `{mid}`, `{invId}`.
  - Run each row twice as A's admin:
    - (a) with B's `iid` and B's IDs → 404;
    - (b) with A's `iid` and B's resource IDs (rows with no resource ID skip this) → 404.
  - Add one more test: every row without a token → 401.
  - Add a guard test that lists the `RequestMappingHandlerMapping` paths under `/api/v1/institutions/` and asserts each one appears in the table. A new endpoint without an isolation row then fails the build.
- [ ] **Step 2: Write `FrameworkErrorsIT`** (deferred from Milestone 1):
  - `DELETE /api/v1/quran/WARSH/structure` → 405 problem JSON;
  - a POST to `/api/v1/auth/login` with malformed JSON → 400 problem JSON;
  - an unknown authenticated path → 404 problem JSON.
- [ ] **Step 3: Run** `./gradlew test` → all green. Fix any endpoint that leaks: that is a bug in the owning task's code, not in the test.
- [ ] **Step 4: Update `README.md`.**
- [ ] **Step 5: Commit** `test(tenancy): prove cross-institution isolation for every tenant endpoint`.
