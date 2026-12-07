# Desktop API Integration

> **DRAFT — PREPARATION ONLY · NOT FROZEN · NOT AUTHORIZED FOR DISTRIBUTION · SOURCE/MOCK ONLY.**
> Flutter consumer sign-offs: PENDING · WP2-EX-01: PROPOSED — NOT ADOPTED · Git: DEFERRED · No native PostgreSQL or deployment authorization.

## 1. Operations by role

| Operation | Method / route | Auth | Admin | Guard | Success fixture |
|---|---|---|---|---|---|
| `login` | POST `/api/v1/auth/login` | none | ✅ | ✅ | [login.200](../04_MOCK_DATA_AND_TESTING/examples/success/login.200.json) |
| `refreshTokens` | POST `/api/v1/auth/refresh` | refresh token in body | ✅ | ✅ | [refreshTokens.200](../04_MOCK_DATA_AND_TESTING/examples/success/refreshTokens.200.json) |
| `logoutCurrentSession` | POST `/api/v1/auth/logout` | Bearer | ✅ | ✅ | [logoutCurrentSession.200](../04_MOCK_DATA_AND_TESTING/examples/success/logoutCurrentSession.200.json) |
| `getOwnProfile` | GET `/api/v1/me` | Bearer | ✅ | ✅ | [getOwnProfile.200](../04_MOCK_DATA_AND_TESTING/examples/success/getOwnProfile.200.json) |
| `changePassword` | POST `/api/v1/auth/password/change` | Bearer | ✅ | ✅ | [changePassword.200](../04_MOCK_DATA_AND_TESTING/examples/success/changePassword.200.json) |
| `requestPasswordReset` | POST `/api/v1/auth/password-reset/request` | none | — | ✅ | [requestPasswordReset.202](../04_MOCK_DATA_AND_TESTING/examples/success/requestPasswordReset.202.json) |
| `verifyPasswordReset` | POST `/api/v1/auth/password-reset/verify` | none | — | ✅ | [verifyPasswordReset.200](../04_MOCK_DATA_AND_TESTING/examples/success/verifyPasswordReset.200.json) |
| `completePasswordReset` | POST `/api/v1/auth/password-reset/complete` | reset grant in body | — | ✅ | [completePasswordReset.200](../04_MOCK_DATA_AND_TESTING/examples/success/completePasswordReset.200.json) |
| `verifyActivationCode` | POST `/api/v1/auth/activation/verify` | none | — | ✅ | [verifyActivationCode.200](../04_MOCK_DATA_AND_TESTING/examples/success/verifyActivationCode.200.json) |
| `setActivationPassword` | POST `/api/v1/auth/activation/password` | setup grant in body | — | ✅ | [setActivationPassword.200](../04_MOCK_DATA_AND_TESTING/examples/success/setActivationPassword.200.json) |
| `registerStudentOrGuard` | POST `/api/v1/admin/accounts/registrations` | Bearer + `Idempotency-Key` | ✅ | — | [registerStudentOrGuard.202](../04_MOCK_DATA_AND_TESTING/examples/success/registerStudentOrGuard.202.json) |
| `reissueActivationCode` | POST `/api/v1/admin/accounts/registrations/{registration_id}/otp/reissue` | Bearer | ✅ | — | [reissueActivationCode.202](../04_MOCK_DATA_AND_TESTING/examples/success/reissueActivationCode.202.json) |
| `recoverPasswordSetup` | POST `/api/v1/admin/accounts/registrations/{registration_id}/password-setup/recover` | Bearer | ✅ | — | [recoverPasswordSetup.202](../04_MOCK_DATA_AND_TESTING/examples/success/recoverPasswordSetup.202.json) |
| `reclaimStudentOrGuardRegistration` | POST `/api/v1/admin/accounts/registrations/reclaim` | Bearer + `Idempotency-Key` | ✅ | — | [reclaimStudentOrGuardRegistration.202](../04_MOCK_DATA_AND_TESTING/examples/success/reclaimStudentOrGuardRegistration.202.json) |
| `registerFacultyOrStaff` | POST `/api/v1/admin/accounts/registrations/employee` | Bearer + `Idempotency-Key` | ✅ (fails closed) | — | [registerFacultyOrStaff.202](../04_MOCK_DATA_AND_TESTING/examples/success/registerFacultyOrStaff.202.json) |
| `reclaimFacultyOrStaffRegistration` | POST `/api/v1/admin/accounts/registrations/employee/reclaim` | Bearer + `Idempotency-Key` | ✅ (fails closed) | — | [reclaimFacultyOrStaffRegistration.202](../04_MOCK_DATA_AND_TESTING/examples/success/reclaimFacultyOrStaffRegistration.202.json) |

Note: the `reclaimFacultyOrStaffRegistration` success fixture is an **idempotent replay** (`meta.idempotent_replay: true`, `not_reported`), and the `registerFacultyOrStaff` fixture shows `outcome_unknown`; use them to test those UI paths.

## 2. HTTP conventions

- `Content-Type: application/json`; `Authorization: Bearer <token>` on bearer operations.
- `Idempotency-Key: <uuid>` on the four register/reclaim operations; a canonical hyphenated UUID, never the nil UUID.
- `registration_id` path value must be a UUID string from a receipt; never build it from user text without validating the format (a non-UUID is `422`).
- Bodies for reissue and recovery are exactly `{}`.
- Parse envelopes for every status; read `Retry-After` on `429`.

## 3. Request DTO notes

- `RegistrationRequest` / `ReclaimRequest`: `role` ∈ {`student`, `guard`}; `identity_kind` limited by role (student → `student`; guard → `employee` or `external_guard`); `building_id` optional UUID or `null`.
- `EmployeeRegistrationRequest` / `EmployeeReclaimRequest`: `role` ∈ {`faculty`, `staff`}; `identity_kind` = `employee`; `attestation.reference` 1–64 printable ASCII without leading/trailing spaces. Never display the reference back after submit and never log it.
- Max lengths: identifier 128, issuer 64, email 254, full name 160.

## 4. Receipt handling

| Receipt | Fields | Notes |
|---|---|---|
| Registration (`registerStudentOrGuard`) | `registration_id`, `registration_state` (`pending_email`), `account_active` (false), `activation_required` (true), `expires_at`, `activation_code_delivery` | State **at creation**, not current status |
| Reclaim / Employee | `registration_id`, `expires_at`, `activation_code_delivery` | No state fields |
| Reissue / Recovery | `registration_id`, `activation_code_delivery` | Never `not_reported` |

Show the `registration_id` (copyable) so the administrator can use it for reissue/recovery in the same working session; there is no lookup API to find it again.

## 5. Mock mode

Mock scenarios to implement (all from fixtures): fresh receipt per delivery label, replay receipt (`idempotent_replay: true`, `not_reported`), every documented `4xx` per operation, `403` budget-style denial, `429` with `Retry-After`, `503`, network failure. Never use real people, IDs or emails.

## 6. API mode (deferred)

Every operation currently answers `503 SERVICE_UNAVAILABLE` on a running backend; Faculty/Staff operations additionally fail closed. See [BACKEND_CONNECTION.md](../05_INTEGRATION_GUIDE/BACKEND_CONNECTION.md).
