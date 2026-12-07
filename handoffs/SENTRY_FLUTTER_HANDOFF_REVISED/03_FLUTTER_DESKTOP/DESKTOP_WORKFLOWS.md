# Desktop Workflows

> **DRAFT — PREPARATION ONLY · NOT FROZEN · NOT AUTHORIZED FOR DISTRIBUTION · SOURCE/MOCK ONLY.**
> Flutter consumer sign-offs: PENDING · WP2-EX-01: PROPOSED — NOT ADOPTED · Git: DEFERRED · No native PostgreSQL or deployment authorization.

Operation rules: [AUTHENTICATION_AND_SESSIONS.md](../01_SHARED_API_CONTRACT/AUTHENTICATION_AND_SESSIONS.md). Error rules: [ERROR_HANDLING.md](../01_SHARED_API_CONTRACT/ERROR_HANDLING.md).

## Shared (Administrator and Guard)

**S1. Sign in** — `login` → store tokens → `getOwnProfile` → `role` is `administrator` → admin shell; `guard` → guard shell; anything else → "use the mobile application", logout, clear tokens. Every `401` → one neutral message.

**S2. Session maintenance** — single-flight `refreshTokens` before expiry or after a bearer `401`; refresh `401`/`503` → clear tokens, sign in. With a 5-minute administrator access token, refresh will be frequent; keep open forms (and their pending `Idempotency-Key`) intact across refresh and re-sign-in of the **same** account; discard them if a different account signs in.

**S3. Profile** — `getOwnProfile`; guards and administrators may have `building` and `authorized_vehicles` like any account; render null/empty states.

**S4. Change password** — as mobile W5: success revokes every session → sign in again.

**S5. Sign out** — `logoutCurrentSession` with `{}`; clear tokens on every outcome.

## Security Guard only

**Entry points (signed out; role unknown).** G1 and G2 start on the sign-in screen, before any session exists, so the app cannot know the role (it comes only from `getOwnProfile` after sign-in). Show both entry points to everyone, labelled **"First-time activation (Security Guards only)"** and **"Forgot password? (Security Guards only)"**, and repeat the note on their screens. Never guess the role from the University ID, never pre-check the identifier and never reveal whether an account exists: the reset request answer stays the neutral `202` and activation refusals stay `400 ACTIVATION_REJECTED`, whatever identifier is entered. After sign-in, the administrator shell shows **no** password-reset or activation entry points (administrators use S4 to change their own password; A3/A4 "Activation help" act on other users' registrations). See [ROLE_ACCESS_MATRIX.md §3](../01_SHARED_API_CONTRACT/ROLE_ACCESS_MATRIX.md#3-ui-rules-derived-from-the-matrix).

**G1. Activation** — University ID + 6-digit code → `verifyActivationCode` → `setup_grant` in memory → `setActivationPassword` → sign in. `ACTIVATION_REJECTED` → "contact an administrator" (no resend).

**G2. Forgot password** — `requestPasswordReset` (neutral `202`) → `verifyPasswordReset` → `completePasswordReset` → sign in.

**G3. Guard operations** — live gate monitoring, plate candidate verification, guard reviews, access logs, device health: **PLANNED — BACKEND CONTRACT PENDING**. Prototype screens only, labelled "Preview — not connected", with local placeholder data; no invented endpoints or JSON; no admission/authorization actions that look functional.

## Administrator only

**A1. Register a Student or Guard**
1. Form: role → allowed identity kinds; University ID; identity issuer; email; full name; optional building UUID.
2. On **Submit** create one `Idempotency-Key` → `registerStudentOrGuard`.
3. `202` → receipt dialog: copyable `registration_id`, `expires_at` (Asia/Manila), delivery label explanation. If `meta.idempotent_replay` is true → "This is the earlier submission's receipt; the code was not re-sent".
4. `provider_rejected` / `not_sent` → offer **Reissue code** (A3) after 60 s. `outcome_unknown` → ask the person whether the email arrived before offering reissue.

Errors: `400 REGISTRATION_INVALID` → review fields; `400 IDEMPOTENCY_KEY_INVALID` → client defect; `401` → refresh/sign in then the admin presses Submit again (same key); `403 ACCESS_DENIED` → "Not permitted or temporarily limited — try again later with the same submission" (no auto-retry, keep key); `409 REGISTRATION_CONFLICT` → conflict message; `409 IDEMPOTENCY_CONFLICT` → the same key was used with different data: discard and resubmit as a new intent; `503`/timeout → "Outcome unknown"; offer a manual **Retry same submission** (same key and body).

**A2. Register Faculty or Staff** — as A1 with `role` faculty/staff, `identity_kind` = `employee` and an attestation reference field (masked after entry, never echoed). Show a persistent notice: "Employee approval policy not yet authorized — the backend refuses these registrations." Mock mode exercises the full flow.

**A3. Activation help: reissue code** — input: `registration_id` (from a receipt). Show the recovery matrix guidance ([ERROR_HANDLING.md §6](../01_SHARED_API_CONTRACT/ERROR_HANDLING.md#6-administrator-activation-recovery-matrix)) and require the administrator to confirm they chose reissue from internal records. `reissueActivationCode` with `{}`.
- `202` → delivery label handling. `409 REISSUE_NOT_ALLOWED` → "Not eligible for reissue; this does not tell you the registration state." `409 DELIVERY_IN_PROGRESS` → wait. `409 REISSUE_EXHAUSTED` → 5-code cap reached. `429 REISSUE_LIMITED` → countdown. `404 REGISTRATION_NOT_FOUND`. `503` → **no replay protection**: confirm with the person whether a new code arrived before any manual retry.

**A4. Activation help: recover password setup** — same pattern with `recoverPasswordSetup`; `409 RECOVERY_NOT_ALLOWED` (e.g. account already active) does not identify the state; requires at least 5 minutes before registration expiry. Never chain A3 and A4 automatically.

**A5. Reclaim an expired registration** (Student/Guard or Faculty/Staff) — same form fields as registration (plus attestation for Faculty/Staff); `Idempotency-Key` discipline as A1. `409 RECLAIM_NOT_ELIGIBLE` → identity mismatch, dependency or ineligibility (not distinguished); `409 RECLAIM_LIMIT_REACHED`; `429 RECLAIM_LIMITED` → countdown.

**A6. Planned administrator features** — account/registration search and listing, building picker, parking management, guest approvals, access logs, device monitoring: **PLANNED — BACKEND CONTRACT PENDING**.
