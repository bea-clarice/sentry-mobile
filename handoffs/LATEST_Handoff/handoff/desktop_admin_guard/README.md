# SENTRY API handoff: Desktop Admin Guard

> **Contract version 1.1.0 (frozen at 1.0.0 on 2026-11-28) - not sent to any team.** Contract source:
> `contracts/openapi/openapi.yaml`; changes after 1.0.0 are listed in `contracts/CHANGELOG.md`. Error codes and route
> names: `contracts/API_NAMING_AND_ERRORS.md`. Generated on 2026-11-29 from contract version 1.1.0 (FIX-02);
> the examples are synthetic responses recorded from the backend test suites (keys, tokens and passwords
> replaced by `EXAMPLE-OPAQUE-...` / `example ...`).

## Basics

* Test backend (local dev stack): `http://127.0.0.1:8765` - started with
  `powershell -ExecutionPolicy Bypass -File backend\scripts\dev_db\start_dev_server.ps1` on the sentry_dev database
  (it creates a new signing key on every start: sign in again after a restart). All paths below start with `/api/v1`.
* Every route is hidden from the server's `/docs`; use `openapi.yaml` in this folder (only your routes).
* Every JSON answer is `{"ok", "data", "error", "meta"}`. Success: `ok: true, error: null`. Failure: `ok: false,
  data: null, error: {code, message, details[]}`. Branch on `error.code` and, for 409/422, on
  `error.details[0].code`; never on `message`. `meta.request_id` identifies the call (quote it in bug reports).
* `503 SERVICE_UNAVAILABLE` means "not available now" (runtime off, database down): retry later; never assume the
  write happened or did not happen - read the state again.
* Never log tokens, device keys, passwords or setup tickets.

## For the desktop app (guards and administrators)

* Sign in with `POST /api/v1/auth/login` (University ID + password); first sign-in of a new account goes through
  `POST /api/v1/auth/first-login` and `/first-login/complete` (see the mobile notes; same routes).
* Guards: review cases (`/api/v1/guard/cases...`: claim, resolve, release), monitoring (`/guard/monitor/...`),
  guest pass checks (`/api/v1/guard/...`), lot spaces. Administrators read cases but do not resolve them.
* Administrators: everything under `/api/v1/admin/...` (users, guards, guests and visits, vehicles, RFID,
  parking configuration, face enrollment, settings, audit, system health, reports and exports, access history) and the
  Phase 6 decision routes (`/api/v1/access/handoffs/...`).
* Lists mask e-mail addresses; reading one record shows the full address. Exports over the row limit run in the
  background (`GET .../reports/exports/{id}` until `ready`, then `/download`).
* Report status filter (contract 1.1.0): `status` on the report GETs, the export body and preset `filters` -
  users `active|pending|suspended|deactivated|no_account`, vehicles `pending|approved|rejected|deactivated|
  unregistered`, guests `pending|approved|rejected|cancelled|expired`, cases `open|claimed|resolved|expired`, rfid
  `active|inactive|revoked`; access, devices, guards and parking have no status (`422` `STATUS_FILTER`).
* Live updates: `POST /api/v1/me/live-ticket`, then WebSocket `/api/v1/ws/updates` with
  `Sec-WebSocket-Protocol: sentry.live.v1, ticket.<ticket>`. Topics for guards: `lot_availability`, `assignment`,
  `review_queue`, `monitor`, `guest_visits`; administrators also `admin_dashboard` (with `area`) and `export_ready`.

## Routes (142)

* `POST /api/v1/auth/login` - Log in with a University ID (guests - e-mail) and password.
* `POST /api/v1/auth/refresh` - Rotate the refresh token and issue a new token pair.
* `POST /api/v1/auth/logout` - Revoke the current session only.
* `GET /api/v1/me` - Read the caller's own profile.
* `POST /api/v1/auth/password/change` - Change the authenticated caller's password.
* `GET /api/v1/admin/audit` - Audit search: Actor, action (prefix*), target_type, target_id, result,
* `GET /api/v1/admin/audit/facets` - Audit facets (admin audit)
* `GET /api/v1/admin/audit/{audit_id}` - Audit read (admin audit)
* `GET /api/v1/admin/dashboard` - Dashboard: All figures (each with computed_at; shared 5 s cache)
* `GET /api/v1/admin/dashboard/{section}` - Dashboard section: Users | vehicles | parking | activity | pending | guards | alerts
* `POST /api/v1/admin/face/enrollments/{enrollment_id}/cancel` - Cancel (admin face)
* `POST /api/v1/admin/face/enrollments/{enrollment_id}/complete` - Complete (admin face)
* `GET /api/v1/admin/general-password` - General view: View (masked) / change; POST .../reveal shows it (audited)
* `POST /api/v1/admin/general-password` - General set: View (masked) / change; POST .../reveal shows it (audited)
* `POST /api/v1/admin/general-password/reveal` - General reveal (admin general password)
* `GET /api/v1/admin/guards` - List guards: List (status, q, limit, offset)
* `POST /api/v1/admin/guards` - Create guard: Create a guard (first login)
* `GET /api/v1/admin/guards/{guard_id}/activity` - Guard activity: Claims and decisions with times, today's counts
* `GET /api/v1/admin/guards/{guard_id}/decision-log` - Guard decision log: That guard's audit entries (redacted)
* `GET /api/v1/admin/guards/{user_id}` - Read guard: Read one guard
* `POST /api/v1/admin/guards/{user_id}/activate` - Activate guard (admin guards)
* `POST /api/v1/admin/guards/{user_id}/deactivate` - Deactivate guard (admin guards)
* `POST /api/v1/admin/guards/{user_id}/suspend` - Suspend guard (admin guards)
* `GET /api/v1/admin/guest-visits` - Admin list: Status, q, date, overdue (FIX-01), limit, offset
* `GET /api/v1/admin/guest-visits/{visit_id}` - Admin read (admin guest visits)
* `POST /api/v1/admin/guest-visits/{visit_id}/approve` - Approve (admin guest visits)
* `POST /api/v1/admin/guest-visits/{visit_id}/cancel` - Admin cancel (admin guest visits)
* `POST /api/v1/admin/guest-visits/{visit_id}/regenerate-code` - Regenerate (admin guest visits)
* `POST /api/v1/admin/guest-visits/{visit_id}/reject` - Reject (admin guest visits)
* `GET /api/v1/admin/guests` - List guests (admin guests)
* `GET /api/v1/admin/guests/{user_id}` - Read guest (admin guests)
* `POST /api/v1/admin/guests/{user_id}/activate` - Activate guest (admin guests)
* `POST /api/v1/admin/guests/{user_id}/deactivate` - Deactivate guest (admin guests)
* `POST /api/v1/admin/guests/{user_id}/suspend` - Suspend guest (admin guests)
* `GET /api/v1/admin/history` - Admin history: Filters: user_id, vehicle_id, lot, result, device, from, to, direction
* `GET /api/v1/admin/history/denied` - Admin denied: The same, result = denied
* `GET /api/v1/admin/history/{attempt_id}` - Admin event (admin history)
* `GET /api/v1/admin/parking/assignments` - List assignments: Filters: status, lot
* `POST /api/v1/admin/parking/assignments/{assignment_id}/reassign` - Reassign (admin parking)
* `POST /api/v1/admin/parking/assignments/{assignment_id}/release` - Release (admin parking)
* `GET /api/v1/admin/parking/conflicts` - Conflicts (admin parking)
* `GET /api/v1/admin/parking/lots` - List lots: Lots with kind, status, capacity, counts
* `POST /api/v1/admin/parking/lots` - Create lot: Create {lot_code B1-B9, name, kind?, status?, capacity?}
* `GET /api/v1/admin/parking/lots/{lot_code}` - Read lot (admin parking)
* `POST /api/v1/admin/parking/lots/{lot_code}/update` - Update lot (admin parking)
* `GET /api/v1/admin/parking/rules` - Get rules: Stored (or default) rules + defaults
* `POST /api/v1/admin/parking/rules` - Set rules (admin parking)
* `GET /api/v1/admin/parking/slot-table` - Slot table: LAYOUT-01: B1-B4 (lot, slot_id, type, pwd); format=csv|json
* `GET /api/v1/admin/parking/slots` - List slots: Filters: lot, kind, state, category, sensed, q
* `POST /api/v1/admin/parking/slots` - Add slot: Add {lot_code, label, compatibility, category?}
* `GET /api/v1/admin/parking/slots/{space_id}` - Read slot (admin parking)
* `POST /api/v1/admin/parking/slots/{space_id}/retire` - Retire slot (admin parking)
* `POST /api/v1/admin/parking/slots/{space_id}/update` - Update slot (admin parking)
* `GET /api/v1/admin/password-resets` - Reset approvals (admin password resets)
* `POST /api/v1/admin/password-resets/{approval_id}/approve` - Approve reset (admin password resets)
* `POST /api/v1/admin/password-resets/{approval_id}/cancel` - Cancel reset (admin password resets)
* `GET /api/v1/admin/reports/access` - Report access (admin reports)
* `GET /api/v1/admin/reports/cases` - Report cases (admin reports)
* `GET /api/v1/admin/reports/devices` - Report devices (admin reports)
* `GET /api/v1/admin/reports/exports` - List exports: Recent export jobs
* `GET /api/v1/admin/reports/exports/{export_id}` - Export status (admin reports)
* `GET /api/v1/admin/reports/exports/{export_id}/download` - Download (admin reports)
* `GET /api/v1/admin/reports/guards` - Report guards (admin reports)
* `GET /api/v1/admin/reports/guests` - Report guests (admin reports)
* `GET /api/v1/admin/reports/parking` - Report parking (admin reports)
* `GET /api/v1/admin/reports/presets` - Presets: Own presets
* `POST /api/v1/admin/reports/presets` - Save preset (admin reports)
* `POST /api/v1/admin/reports/presets/{preset_id}/delete` - Delete preset (admin reports)
* `GET /api/v1/admin/reports/rfid` - Report rfid (admin reports)
* `GET /api/v1/admin/reports/runs` - Runs: Run/export/download history (mine=true for own)
* `GET /api/v1/admin/reports/users` - Report users (admin reports)
* `GET /api/v1/admin/reports/vehicles` - Report vehicles (admin reports)
* `POST /api/v1/admin/reports/{report}/export` - Export (admin reports)
* `GET /api/v1/admin/reviews/pending` - Pending reviews: Open/claimed cases and who holds them
* `GET /api/v1/admin/rfid` - List rfid: List + filters (status, user_id, q, limit, offset)
* `POST /api/v1/admin/rfid` - Register rfid: Register {rfid_uid, user_id, vehicle_id?, tag_ref?}
* `GET /api/v1/admin/rfid/requests` - List requests: Link requests and lost/damaged reports (status filter)
* `POST /api/v1/admin/rfid/requests/{request_id}/close` - Close request (admin rfid)
* `GET /api/v1/admin/rfid/{credential_id}` - Read rfid (admin rfid)
* `POST /api/v1/admin/rfid/{credential_id}/activate` - Activate rfid (admin rfid)
* `GET /api/v1/admin/rfid/{credential_id}/activity` - Rfid activity: Reads of this tag from Phase 5 + Phase 6 decisions
* `POST /api/v1/admin/rfid/{credential_id}/assign` - Assign rfid (admin rfid)
* `POST /api/v1/admin/rfid/{credential_id}/deactivate` - Deactivate rfid (admin rfid)
* `POST /api/v1/admin/rfid/{credential_id}/link` - Link rfid (admin rfid)
* `POST /api/v1/admin/rfid/{credential_id}/replace` - Replace rfid (admin rfid)
* `GET /api/v1/admin/settings` - Settings read: Current document, version, bounds, read-only config
* `POST /api/v1/admin/settings` - Settings save (admin settings)
* `GET /api/v1/admin/settings/history` - Settings history (admin settings)
* `GET /api/v1/admin/system/dead-letters` - Dead letters: Handoffs over the delivery limit (FACE-01)
* `POST /api/v1/admin/system/dead-letters/{handoff_id}/retry` - Dead letter retry (admin system)
* `GET /api/v1/admin/system/devices` - Devices: Kind, status, q, limit, offset
* `GET /api/v1/admin/system/devices/{producer_id}` - Device: Heartbeats and recent events
* `GET /api/v1/admin/system/email` - Email status: Resend status: provider, sender, allowlist size
* `GET /api/v1/admin/system/health` - Health: Database, runners' last run, queue backlogs
* `GET /api/v1/admin/users` - List users: List + filters (role, status, q, limit, offset)
* `POST /api/v1/admin/users` - Create user: Create any role but guest (ACCT-03: first-login state,
* `GET /api/v1/admin/users/{user_id}` - Read user: Read one
* `POST /api/v1/admin/users/{user_id}/activate` - Activate user: Lift a deactivation or suspension
* `POST /api/v1/admin/users/{user_id}/deactivate` - Deactivate user (admin users)
* `GET /api/v1/admin/users/{user_id}/face` - Read: Status and history
* `POST /api/v1/admin/users/{user_id}/face/re-enroll` - Re enroll: The same; the old template ends when the new one completes
* `POST /api/v1/admin/users/{user_id}/face/start` - Start (admin users)
* `POST /api/v1/admin/users/{user_id}/face/withdraw` - Withdraw (admin users)
* `GET /api/v1/admin/users/{user_id}/first-login` - First login state: First-login state
* `POST /api/v1/admin/users/{user_id}/password-reset` - Password reset (admin users)
* `GET /api/v1/admin/users/{user_id}/status` - User status: Pending / active / deactivated / suspended
* `POST /api/v1/admin/users/{user_id}/suspend` - Suspend user (admin users)
* `POST /api/v1/admin/users/{user_id}/update` - Update user: Edit full name, building, e-mail (before first login)
* `POST /api/v1/admin/users/{user_id}/vehicles` - Add user vehicle: RULES-01: add an approved vehicle {vehicle_type, plate?
* `GET /api/v1/admin/vehicles` - List vehicles: List + filters (status, vehicle_type, owner_user_id, q,
* `GET /api/v1/admin/vehicles/{vehicle_id}` - Read vehicle (admin vehicles)
* `POST /api/v1/admin/vehicles/{vehicle_id}/approve` - Approve vehicle (admin vehicles)
* `POST /api/v1/admin/vehicles/{vehicle_id}/deactivate` - Deactivate vehicle (admin vehicles)
* `POST /api/v1/admin/vehicles/{vehicle_id}/reject` - Reject vehicle (admin vehicles)
* `POST /api/v1/admin/vehicles/{vehicle_id}/transfer` - Transfer vehicle (admin vehicles)
* `POST /api/v1/admin/vehicles/{vehicle_id}/update` - Admin edit vehicle (admin vehicles)
* `POST /api/v1/auth/first-login` - First login (first login)
* `POST /api/v1/auth/first-login/complete` - First login complete (first login)
* `POST /api/v1/guard/guest-code/car-check` - Car check (guard guest code)
* `POST /api/v1/guard/guest-code/lookup` - Lookup (guard guest code)
* `POST /api/v1/guard/guest-code/manual-entry` - Manual entry (guard guest code)
* `POST /api/v1/guard/guest-code/mismatch` - Mismatch (guard guest code)
* `GET /api/v1/guard/guest-visits/today` - Today (guard guest code)
* `GET /api/v1/me/face` - Mine: Own status: enrolled | not_enrolled | withdrawn
* `POST /api/v1/me/live-ticket` - Live ticket: Bearer (every role) -> {ticket, expires_in, protocol, path}: one use, 30 s
* `POST /api/v1/access/handoffs/claim` - Claim: Administrator (Phase 4 RBAC)
* `POST /api/v1/access/handoffs/{handoff_id}/decide` - Decide: Administrator
* `POST /api/v1/access/handoffs/{handoff_id}/release` - Release: Administrator
* `POST /api/v1/access/reviews` - Review: Guard or administrator
* `GET /api/v1/parking/lots/availability` - Availability: Per-lot availability counts (student/guard/administrator)
* `GET /api/v1/parking/lots/{lot_code}/spaces` - Lot spaces: Per-slot status, no identities (guard/administrator)
* `GET /api/v1/parking/maps` - Maps: MAP-01: lots B1-B5 with map state and slot totals (as availability)
* `GET /api/v1/parking/maps/{lot_code}` - Lot map: MAP-01: one lot's layout + live slot status (as availability)
* `GET /api/v1/parking/me/assignment` - My assignment: The caller's live assignment (student/guard/administrator)
* `GET /api/v1/guard/cases` - List cases: Open review cases, filters + paging
* `GET /api/v1/guard/cases/{case_type}/{case_id}` - Read case: One case with its context
* `POST /api/v1/guard/cases/{case_type}/{case_id}/claim` - Claim: Claim (exactly one guard wins)
* `POST /api/v1/guard/cases/{case_type}/{case_id}/release` - Release: Release a claim
* `POST /api/v1/guard/cases/{case_type}/{case_id}/resolve` - Resolve: Approve/deny with a reason (needs your claim)
* `GET /api/v1/guard/monitor/cameras` - Monitor cameras: Per-camera liveness
* `GET /api/v1/guard/monitor/events` - Monitor events: Recent event feed
* `GET /api/v1/guard/monitor/lots` - Monitor lots: Per-lot occupancy summary (B5 = overflow)

## authentication

### `POST /api/v1/auth/login`

Log in with a University ID (guests - e-mail) and password.

Auth: public.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `identifier` | string | yes | minLength 1; maxLength 128 |
| `password` | string | yes | minLength 1; maxLength 1024; format password |

Example request:

```http
POST /api/v1/auth/login HTTP/1.1
Content-Type: application/json

{
  "identifier": "EXAMPLE-ID-0001",
  "password": "example passphrase only"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "access_token": "EXAMPLE-OPAQUE-ACCESS-TOKEN",
    "refresh_token": "EXAMPLE-OPAQUE-REFRESH-TOKEN",
    "token_type": "bearer",
    "access_expires_at": "2026-11-21T02:15:00Z",
    "refresh_expires_at": "2026-11-22T02:00:00Z"
  },
  "error": null,
  "meta": {
    "request_id": "90000000-0000-4000-8000-000000000001",
    "timestamp": "2026-11-21T02:00:00Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_FAILED`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/auth/refresh`

Rotate the refresh token and issue a new token pair.

Auth: bearer, roles `student`, `guard`, `administrator`, `faculty`, `staff`, `guest`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `refresh_token` | string | yes | minLength 1; maxLength 256; format password |

Example request:

```http
POST /api/v1/auth/refresh HTTP/1.1
Content-Type: application/json

{
  "refresh_token": "EXAMPLE-OPAQUE-REFRESH-TOKEN"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "access_token": "EXAMPLE-OPAQUE-ACCESS-TOKEN-2",
    "refresh_token": "EXAMPLE-OPAQUE-REFRESH-TOKEN-2",
    "token_type": "bearer",
    "access_expires_at": "2026-11-21T03:15:00Z",
    "refresh_expires_at": "2026-11-22T03:00:00Z"
  },
  "error": null,
  "meta": {
    "request_id": "90000000-0000-4000-8000-000000000008",
    "timestamp": "2026-11-21T03:00:00Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_FAILED`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/auth/logout`

Revoke the current session only.

Auth: bearer, roles `student`, `guard`, `administrator`, `faculty`, `staff`, `guest`.

Example request:

```http
POST /api/v1/auth/logout HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{}
```

Example response (200):

```json
{
  "ok": true,
  "data": null,
  "error": null,
  "meta": {
    "request_id": "90000000-0000-4000-8000-000000000009",
    "timestamp": "2026-11-21T04:00:00Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## profile

### `GET /api/v1/me`

Read the caller's own profile.

Auth: bearer, roles `student`, `guard`, `administrator`, `faculty`, `staff`.

Example request:

```http
GET /api/v1/me HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "id": "10000000-0000-4000-8000-000000000001",
    "display_code": "EXAMPLE-USER-01",
    "full_name": "Example Student",
    "role": "student",
    "building": {
      "id": "20000000-0000-4000-8000-000000000001",
      "code": "EXAMPLE-BLDG",
      "name": "Example Building"
    },
    "email": "example.student@example.invalid",
    "authorized_vehicles": [
      {
        "id": "30000000-0000-4000-8000-000000000001",
        "display_code": "EXAMPLE-VEH-01",
        "vehicle_type": "car",
        "normalized_plate": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "90000000-0000-4000-8000-000000000002",
    "timestamp": "2026-11-21T02:00:00Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 503 `SERVICE_UNAVAILABLE`.


## password

### `POST /api/v1/auth/password/change`

Change the authenticated caller's password.

Auth: bearer, roles `student`, `guard`, `administrator`, `faculty`, `staff`, `guest`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `current_password` | string | yes | minLength 1; maxLength 1024; format password |
| `new_password` | string | yes | minLength 1; maxLength 1024; format password |

Example request:

```http
POST /api/v1/auth/password/change HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "current_password": "example current passphrase",
  "new_password": "example new passphrase only"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": null,
  "error": null,
  "meta": {
    "request_id": "90000000-0000-4000-8000-000000000010",
    "timestamp": "2026-11-21T05:00:00Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 400 `CURRENT_PASSWORD_INVALID`, `PASSWORD_POLICY_REJECTED`; 401 `AUTHENTICATION_REQUIRED`; 409 `PASSWORD_CHANGE_CONFLICT`; 422 `VALIDATION_ERROR`; 429 `PASSWORD_CHANGE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.


## admin-audit

### `GET /api/v1/admin/audit`

Audit search: Actor, action (prefix*), target_type, target_id, result,

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `actor` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `action` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `target_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `target_id` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `result` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 100000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/audit HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 117779,
    "limit": 25,
    "offset": 0,
    "entries": [
      {
        "audit_id": "acfe2d8f-4850-4a75-ae13-0057a872ae67",
        "created_at": "2026-11-27T23:30:10.717624+00:00",
        "actor_user_id": "eb11596f-ac88-4f40-af9b-49d084370fde",
        "actor": "a02sta-0a6f472b-163b5e",
        "actor_role": "staff",
        "action": "auth_login_success",
        "target_type": "auth_session",
        "target_id": "2da3ba00-7e59-4ce4-a64d-4aa446569570",
        "result": "success",
        "details": {
          "outcome": "success",
          "account_id": "3beb9953-6d44-4471-a9e6-545e323c84fb",
          "subject_user_id": "eb11596f-ac88-4f40-af9b-49d084370fde"
        }
      },
      {
        "audit_id": "2161f2fe-a414-4113-9a9a-b0f07af92e3b",
        "created_at": "2026-11-27T23:30:10.639666+00:00",
        "actor_user_id": null,
        "actor": null,
        "actor_role": null,
        "action": "auth_login_attempt",
        "target_type": "auth_login",
        "target_id": null,
        "result": "success",
        "details": {
          "admitted": true
        }
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "6cb46265-150a-4039-8ea1-d276af81b3b8",
    "timestamp": "2026-11-27T23:30:13.281135Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `ACTION_FILTER`, `ACTOR_FILTER`, `RESULT_FILTER`, `TARGET_FILTER`.

### `GET /api/v1/admin/audit/facets`

Audit facets (admin audit)

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/audit/facets HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "target_types": [
      "admin01_probe",
      "auth_account"
    ],
    "results": [
      "success",
      "failure"
    ]
  },
  "error": null,
  "meta": {
    "request_id": "c27eeed8-e509-4495-940e-f2d240a11a75",
    "timestamp": "2026-11-27T23:30:13.311045Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/audit/{audit_id}`

Audit read (admin audit)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `audit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/audit/{audit_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "audit_id": "e5002ef4-0f9e-4330-9538-9fea497d0a8f",
    "created_at": "2026-11-27T23:30:16.965009+00:00",
    "actor_user_id": "ea7deb0d-e23b-4d5e-bbfb-ea158ff90ba2",
    "actor": "p4adm-0a6f472b-23b07d",
    "actor_role": "administrator",
    "action": "admin01.synthetic_probe",
    "target_type": "admin01_probe",
    "target_id": "probe-1",
    "result": "failure",
    "details": {
      "email": "a***@example.invalid",
      "plate": "AD***",
      "token": "EXAMPLE-OPAQUE-TOKEN",
      "nested": {
        "api_key": "EXAMPLE-OPAQUE-APIKEY"
      },
      "reason": "call a***@example.invalid",
      "outcome": "deny"
    },
    "request_id": null,
    "correlation_id": null
  },
  "error": null,
  "meta": {
    "request_id": "2aca3abb-c595-431f-8555-14113f6d6e2d",
    "timestamp": "2026-11-27T23:30:16.979294Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-dashboard

### `GET /api/v1/admin/dashboard`

Dashboard: All figures (each with computed_at; shared 5 s cache)

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/dashboard HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "users": {
      "total": 20070,
      "students": 11284,
      "faculty": 1126,
      "staff": 750,
      "guards": 2147,
      "administrators": 2886,
      "members": 13160,
      "by_status": {
        "pending": 1750,
        "active": 17749,
        "suspended": 125,
        "deactivated": 53
      },
      "without_account": 393,
      "computed_at": "2026-11-27T23:30:12.494678+00:00",
      "query_ms": 28.4
    },
    "vehicles": {
      "total_active": 7027,
      "cars": 5804,
      "motorcycles": 1223,
      "registration": {
        "approved": 3017,
        "pending": 601,
        "rejected": 189,
        "deactivated": 267,
        "unregistered": 4001
      },
      "pending_cars": 390,
      "pending_motorcycles": 211,
      "note": "unregistered = vehicles created before ACCT-02 (no registration record; Phase 6 treats them as allowed)",
      "computed_at": "2026-11-27T23:30:12.494678+00:00",
      "query_ms": 9.2
    },
    "parking": {
      "lots": [
        {
          "lot_code": "B1",
          "name": "Lot B1",
          "kind": "sensed",
          "status": "open",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/dashboard/{section}`

Dashboard section: Users | vehicles | parking | activity | pending | guards | alerts

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `section` | path | yes | `{"type": "string"}` |

Example request:

```http
GET /api/v1/admin/dashboard/{section} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 20070,
    "students": 11284,
    "faculty": 1126,
    "staff": 750,
    "guards": 2147,
    "administrators": 2886,
    "members": 13160,
    "by_status": {
      "pending": 1750,
      "active": 17749,
      "suspended": 125,
      "deactivated": 53
    },
    "without_account": 393,
    "by_role_and_status": {
      "guard": {
        "pending": 102,
        "active": 1950,
        "suspended": 42,
        "deactivated": 53
      },
      "guest": {
        "pending": 75,
        "active": 1744,
        "suspended": 36,
        "deactivated": 0
      },
      "administrator": {
        "pending": 3,
        "active": 2883,
        "suspended": 0,
        "deactivated": 0
      },
      "staff": {
        "pending": 42,
        "active": 708,
        "suspended": 0,
        "deactivated": 0
      },
      "student": {
        "pending": 1408,
        "active": 9458,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-face

### `POST /api/v1/admin/face/enrollments/{enrollment_id}/cancel`

Cancel (admin face)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `enrollment_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/face/enrollments/{enrollment_id}/cancel HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "enrollment_id": "53adc606-4c0d-4e8c-9dd2-dfd7a2264a17",
    "state": "cancelled",
    "device": null,
    "consent_reference": "CONSENT-FORM-0001",
    "consent_version": "unspecified",
    "consented_at": "2026-11-27T23:31:17.457517+00:00",
    "started_at": "2026-11-27T23:31:17.457517+00:00",
    "expires_at": "2026-11-28T23:31:17.457517+00:00",
    "completed_at": null,
    "closed_at": "2026-11-27T23:31:17.477721+00:00",
    "reason_code": "CANCELLED",
    "template_id": null,
    "template_version": null,
    "template_status": null
  },
  "error": null,
  "meta": {
    "request_id": "859282ac-9622-413e-a70d-409743fd8bff",
    "timestamp": "2026-11-27T23:31:17.483657Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/face/enrollments/{enrollment_id}/complete`

Complete (admin face)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `enrollment_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `template_id` | string | yes | maxLength 100 |
| `template_version` | string | yes | maxLength 100 |

Example request:

```http
POST /api/v1/admin/face/enrollments/{enrollment_id}/complete HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "template_id": "mock-2afc88b66760d81efa431029",
  "template_version": "mock-1"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "enrollment_id": "7d535304-99d3-4d7a-85a5-3a199ce323eb",
    "state": "completed",
    "device": null,
    "consent_reference": "CONSENT-FORM-0001",
    "consent_version": "unspecified",
    "consented_at": "2026-11-27T23:31:10.377600+00:00",
    "started_at": "2026-11-27T23:31:10.377600+00:00",
    "expires_at": "2026-11-28T23:31:10.377600+00:00",
    "completed_at": "2026-11-27T23:31:10.398632+00:00",
    "closed_at": null,
    "reason_code": null,
    "template_id": "mock-2afc88b66760d81efa431029",
    "template_version": "mock-1",
    "template_status": "active"
  },
  "error": null,
  "meta": {
    "request_id": "5f0300f1-96b5-4c63-9e0a-bdc9028f5961",
    "timestamp": "2026-11-27T23:31:10.429415Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `ACCOUNT_ON_HOLD`, `ENROLLMENT_CLOSED`, `ENROLLMENT_EXPIRED`, `FACE_ROLE_NOT_ALLOWED`, `MOCK_MODE_ONLY`, `TEMPLATE_ID_REUSED`.


## admin-general-password

### `GET /api/v1/admin/general-password`

General view: View (masked) / change; POST .../reveal shows it (audited)

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/general-password HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "set": true,
    "readable": true,
    "masked": "??????????",
    "version": 224,
    "updated_at": "2026-11-27T23:30:02.939024+00:00",
    "updated_by_user_id": "092e1825-c090-42cf-97dd-72af079848e4",
    "expires_after_hours": 24.0,
    "locks_after_wrong_tries": 5,
    "key": "EXAMPLE-OPAQUE-KEY"
  },
  "error": null,
  "meta": {
    "request_id": "b3ec0629-a677-4942-b11d-22619905833a",
    "timestamp": "2026-11-27T23:30:02.970269Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/general-password`

General set: View (masked) / change; POST .../reveal shows it (audited)

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `password` | string | yes | format password |

Example request:

```http
POST /api/v1/admin/general-password HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "password": "example passphrase only"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "set": true,
    "readable": true,
    "masked": "??????????",
    "version": 223,
    "updated_at": "2026-11-27T23:29:14.977450+00:00",
    "updated_by_user_id": "97275b82-9838-4851-8dad-1e4933c81e44",
    "expires_after_hours": 24.0,
    "locks_after_wrong_tries": 5,
    "key": "EXAMPLE-OPAQUE-KEY"
  },
  "error": null,
  "meta": {
    "request_id": "480bd21e-777d-4677-8f4e-fba1ac187eba",
    "timestamp": "2026-11-27T23:29:14.999197Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `GENERAL_PASSWORD_INVALID`.

### `POST /api/v1/admin/general-password/reveal`

General reveal (admin general password)

Auth: bearer, roles `administrator`.

Example request:

```http
POST /api/v1/admin/general-password/reveal HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "password": "example passphrase only",
    "version": 224
  },
  "error": null,
  "meta": {
    "request_id": "8e7435d5-7dc1-4b0c-87b9-5bc73a946f98",
    "timestamp": "2026-11-27T23:30:03.013177Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-guards

### `GET /api/v1/admin/guards`

List guards: List (status, q, limit, offset)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 100}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/guards HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 2147,
    "limit": 25,
    "offset": 0,
    "users": [
      {
        "user_id": "5c16acd4-554d-4135-9575-fd433a12897b",
        "university_id": "a3-e3c25d57",
        "full_name": "Synthetic guard",
        "role": "guard",
        "email": "a***@example.invalid",
        "email_verified": true,
        "building_id": null,
        "display_code": "U-5C16ACD4554D41359575",
        "status": "active",
        "status_reason": null,
        "created_at": "2026-11-27T23:30:06.923907+00:00",
        "password_set_at": "example passphrase only"
      },
      {
        "user_id": "d62d2f1b-119b-4093-b3f4-2395f4317117",
        "university_id": "a3-cd0f1d8d",
        "full_name": "Synthetic guard",
        "role": "guard",
        "email": "a***@example.invalid",
        "email_verified": true,
        "building_id": null,
        "display_code": "U-D62D2F1B119B4093B3F4",
        "status": "active",
        "status_reason": null,
        "created_at": "2026-11-27T23:30:05.152383+00:00",
        "password_set_at": "example passphrase only"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "6acdd529-c8ac-4714-a73c-0813d0bf719a",
    "timestamp": "2026-11-27T23:30:13.568627Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guards`

Create guard: Create a guard (first login)

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `university_id` | string | yes | minLength 1; maxLength 128 |
| `email` | string | yes | minLength 3; maxLength 254 |
| `full_name` | string | yes | minLength 1; maxLength 160 |
| `building_id` | string or null | no | format uuid |
| `face_enrollment` | object or null | no |  |

Example request:

```http
POST /api/v1/admin/guards HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "university_id": "ADM01-G-4c36a4ee",
  "email": "person3@example.invalid",
  "full_name": "Synthetic Guard 4c36a4ee"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "43e975b6-c610-4a5a-a93d-802cf3b03e33",
    "university_id": "adm01-g-4c36a4ee",
    "full_name": "Synthetic Guard 4c36a4ee",
    "role": "guard",
    "email": "person3@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-43E975B6C6104A5AA93D",
    "status": "first_login",
    "status_reason": null,
    "created_at": "2026-11-27T23:30:15.379705+00:00",
    "password_set_at": null,
    "first_login": {
      "state": "first_login",
      "expires_at": "2026-11-28T23:30:15.379705+00:00",
      "reason": "created"
    }
  },
  "error": null,
  "meta": {
    "request_id": "3faecbbf-f24c-487c-aab1-37366580aa46",
    "timestamp": "2026-11-27T23:30:15.399504Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/guards/{guard_id}/activity`

Guard activity: Claims and decisions with times, today's counts

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `guard_id` | path | yes | `{"type": "string", "format": "uuid"}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 50}` |

Example request:

```http
GET /api/v1/admin/guards/{guard_id}/activity HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "guard_id": "5868cd09-a5bb-42fd-ad82-8d808d82b1eb",
    "summary": {
      "claims_total": 2,
      "claims_today": 2,
      "claims_open": 1,
      "decisions_total": 1,
      "decisions_today": 1
    },
    "claims": [
      {
        "claim_id": "7e3ef5eb-30c4-4125-82ad-dd0d08473ff4",
        "case_type": "access",
        "case_id": "9cb5759b-b285-4d4d-8aea-7990109981d7",
        "claimed_at": "2026-11-27T23:30:16.284061+00:00",
        "expires_at": "2026-11-27T23:40:16.284061+00:00",
        "released_at": null,
        "release_reason": null,
        "live": true
      },
      {
        "claim_id": "094ea073-1e09-4f58-8ef6-dbc52b79cd23",
        "case_type": "access",
        "case_id": "dbac5c45-ec7e-4b13-a7d0-0ad8725afe7d",
        "claimed_at": "2026-11-27T23:30:16.212195+00:00",
        "expires_at": "2026-11-27T23:40:16.212195+00:00",
        "released_at": "2026-11-27T23:30:16.232109+00:00",
        "release_reason": "resolved",
        "live": false
      }
    ],
    "decisions": [
      {
        "case_type": "access",
        "case_id": "dbac5c45-ec7e-4b13-a7d0-0ad8725afe7d",
        "decision": "deny",
        "reason": "Synthetic guard checked the vehicle on camera",
        "decided_at": "2026-11-27T23:30:16.232109+00:00"
      }
    ]
  },
  "error": null,
  "meta": {
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/guards/{guard_id}/decision-log`

Guard decision log: That guard's audit entries (redacted)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `guard_id` | path | yes | `{"type": "string", "format": "uuid"}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 100000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/guards/{guard_id}/decision-log HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 5,
    "limit": 50,
    "offset": 0,
    "entries": [
      {
        "audit_id": "263d5f78-7bf9-44f1-90dd-73f846a1079c",
        "created_at": "2026-11-27T23:30:16.284061+00:00",
        "actor_user_id": "5868cd09-a5bb-42fd-ad82-8d808d82b1eb",
        "actor": "p4gua-0a6f472b-b61278",
        "actor_role": "guard",
        "action": "phase9.case_claimed",
        "target_type": "phase9",
        "target_id": "access:9cb5759b-b285-4d4d-8aea-7990109981d7",
        "result": "success",
        "details": {
          "claim_id": "7e3ef5eb-30c4-4125-82ad-dd0d08473ff4"
        }
      },
      {
        "audit_id": "cacf217f-82ea-4900-953e-95c3d0c51722",
        "created_at": "2026-11-27T23:30:16.232109+00:00",
        "actor_user_id": "5868cd09-a5bb-42fd-ad82-8d808d82b1eb",
        "actor": "p4gua-0a6f472b-b61278",
        "actor_role": "guard",
        "action": "phase9.case_resolved",
        "target_type": "phase9",
        "target_id": "access:dbac5c45-ec7e-4b13-a7d0-0ad8725afe7d",
        "result": "success",
        "details": {
          "decision": "deny",
          "review_id": "bb262fab-ec2d-41fa-baa8-2f540108157a"
        }
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "f68820fb-597b-4f9e-80a8-95cd6264e48a",
    "timestamp": "2026-11-27T23:30:16.345803Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/guards/{user_id}`

Read guard: Read one guard

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/guards/{user_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "43e975b6-c610-4a5a-a93d-802cf3b03e33",
    "university_id": "adm01-g-4c36a4ee",
    "full_name": "Synthetic Guard 4c36a4ee",
    "role": "guard",
    "email": "person3@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-43E975B6C6104A5AA93D",
    "status": "active",
    "status_reason": null,
    "created_at": "2026-11-27T23:30:15.379705+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "7b86fd7e-be5a-4321-84cb-e68b468e5e8e",
    "timestamp": "2026-11-27T23:30:15.740863Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guards/{user_id}/activate`

Activate guard (admin guards)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/guards/{user_id}/activate HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "43e975b6-c610-4a5a-a93d-802cf3b03e33",
    "university_id": "adm01-g-4c36a4ee",
    "full_name": "Synthetic Guard 4c36a4ee",
    "role": "guard",
    "email": "person3@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-43E975B6C6104A5AA93D",
    "status": "active",
    "status_reason": null,
    "created_at": "2026-11-27T23:30:15.379705+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "b75b97f1-b05a-4bb4-bd41-b20866f78dc0",
    "timestamp": "2026-11-27T23:30:15.887650Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guards/{user_id}/deactivate`

Deactivate guard (admin guards)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 10; maxLength 500 |

Example request:

```http
POST /api/v1/admin/guards/{user_id}/deactivate HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Synthetic contract ended"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "43e975b6-c610-4a5a-a93d-802cf3b03e33",
    "university_id": "adm01-g-4c36a4ee",
    "full_name": "Synthetic Guard 4c36a4ee",
    "role": "guard",
    "email": "person3@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-43E975B6C6104A5AA93D",
    "status": "deactivated",
    "status_reason": "Synthetic contract ended",
    "created_at": "2026-11-27T23:30:15.379705+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "df722bd1-3c58-42df-b6b6-570dcc9c6c6a",
    "timestamp": "2026-11-27T23:30:15.918056Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guards/{user_id}/suspend`

Suspend guard (admin guards)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 10; maxLength 500 |

Example request:

```http
POST /api/v1/admin/guards/{user_id}/suspend HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Synthetic suspension for ADMIN-01"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "43e975b6-c610-4a5a-a93d-802cf3b03e33",
    "university_id": "adm01-g-4c36a4ee",
    "full_name": "Synthetic Guard 4c36a4ee",
    "role": "guard",
    "email": "person3@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-43E975B6C6104A5AA93D",
    "status": "suspended",
    "status_reason": "Synthetic suspension for ADMIN-01",
    "created_at": "2026-11-27T23:30:15.379705+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "5a3db82a-70fd-4649-81c6-32dc7df991e0",
    "timestamp": "2026-11-27T23:30:15.806807Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-guest-visits

### `GET /api/v1/admin/guest-visits`

Admin list: Status, q, date, overdue (FIX-01), limit, offset

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 100}, {"type": "null"}]}` |
| `date` | query | no | `{"anyOf": [{"type": "string", "format": "date"}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |
| `overdue` | query | no | `{"anyOf": [{"type": "boolean"}, {"type": "null"}]}` |

Example request:

```http
GET /api/v1/admin/guest-visits HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 93,
    "limit": 100,
    "offset": 0,
    "visits": [
      {
        "visit_id": "50e3c7fe-ba04-4931-93eb-b14ba475e1ad",
        "status": "approved",
        "gate_state": "inside",
        "visit_date": "2026-11-28",
        "arrival_at": "2026-11-27T18:32:56.723531+00:00",
        "departure_at": "2026-11-27T21:32:56.723531+00:00",
        "valid_from": "2026-11-27T18:02:56.723531+00:00",
        "valid_until": "2026-11-27T22:02:56.723531+00:00",
        "purpose": "Synthetic meeting",
        "host": "Registrar",
        "vehicle": null,
        "decision_reason": null,
        "decided_at": "2026-11-27T23:32:56.702835+00:00",
        "entered_at": "2026-11-27T18:32:56.723531+00:00",
        "left_at": null,
        "closed_by": null,
        "created_at": "2026-11-27T23:32:56.672195+00:00",
        "version": 2,
        "guest_user_id": "5aee4b2d-4c3a-48c7-ac36-868e54e7f68a",
        "guest_name": "Synthetic Guest",
        "guest_id": "GUEST-JJ68PQ784X",
        "email": "a***@example.invalid",
        "overdue": true
      },
      {
        "visit_id": "2c704460-2fb4-4b5e-a2a0-b7d20b56fa7f",
        "status": "approved",
        "gate_state": "inside",
        "visit_date": "2026-11-27",
        "arrival_at": "2026-11-27T15:38:15.564150+00:00",
        "departure_at": "2026-11-27T15:41:15.564150+00:00",
        "valid_from": "2026-11-27T15:08:15.564150+00:00",
        "valid_until": "2026-11-27T16:11:15.564150+00:00",
        "purpose": "Synthetic meeting",
        "host": "Registrar",
        "vehicle": {
          "vehicle_type": "motorcycle",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/guest-visits/{visit_id}`

Admin read (admin guest visits)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/guest-visits/{visit_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "50e3c7fe-ba04-4931-93eb-b14ba475e1ad",
    "status": "approved",
    "gate_state": "inside",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T18:32:56.723531+00:00",
    "departure_at": "2026-11-27T21:32:56.723531+00:00",
    "valid_from": "2026-11-27T18:02:56.723531+00:00",
    "valid_until": "2026-11-27T22:02:56.723531+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": null,
    "decision_reason": null,
    "decided_at": "2026-11-27T23:32:56.702835+00:00",
    "entered_at": "2026-11-27T18:32:56.723531+00:00",
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:32:56.672195+00:00",
    "version": 2,
    "guest_user_id": "5aee4b2d-4c3a-48c7-ac36-868e54e7f68a",
    "guest_name": "Synthetic Guest",
    "guest_id": "GUEST-JJ68PQ784X",
    "email": "person5@example.invalid",
    "phone": "+63 900 000 0000",
    "organization": null,
    "plate_is_campus_vehicle": false,
    "history": [
      {
        "at": "2026-11-27T23:32:56.672195+00:00",
        "action": "created",
        "from": null,
        "to": "pending",
        "reason": null
      },
      {
        "at": "2026-11-27T23:32:56.702835+00:00",
        "action": "approved",
        "from": "pending",
        "to": "approved",
        "reason": null
      }
    ],
    "overdue": true,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guest-visits/{visit_id}/approve`

Approve (admin guest visits)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/guest-visits/{visit_id}/approve HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "50e3c7fe-ba04-4931-93eb-b14ba475e1ad",
    "status": "approved",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:37:56.662056+00:00",
    "departure_at": "2026-11-28T02:37:56.662056+00:00",
    "valid_from": "2026-11-27T23:07:56.662056+00:00",
    "valid_until": "2026-11-28T03:07:56.662056+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": null,
    "decision_reason": null,
    "decided_at": "2026-11-27T23:32:56.702835+00:00",
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:32:56.672195+00:00",
    "version": 2,
    "guest_user_id": "5aee4b2d-4c3a-48c7-ac36-868e54e7f68a",
    "guest_name": "Synthetic Guest",
    "guest_id": "GUEST-JJ68PQ784X",
    "email": "person5@example.invalid",
    "phone": "+63 900 000 0000",
    "organization": null,
    "plate_is_campus_vehicle": false,
    "history": [
      {
        "at": "2026-11-27T23:32:56.672195+00:00",
        "action": "created",
        "from": null,
        "to": "pending",
        "reason": null
      },
      {
        "at": "2026-11-27T23:32:56.702835+00:00",
        "action": "approved",
        "from": "pending",
        "to": "approved",
        "reason": null
      }
    ],
    "overdue": false,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `PASS_CODE_SPACE_EXHAUSTED`, `VISIT_NOT_PENDING`.

### `POST /api/v1/admin/guest-visits/{visit_id}/cancel`

Admin cancel (admin guest visits)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | maxLength 600 |

Example request:

```http
POST /api/v1/admin/guest-visits/{visit_id}/cancel HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "GUEST-01 synthetic reason"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "3f0a2b8b-279f-4011-bc7a-d5861df8abb5",
    "status": "cancelled",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:09.023315+00:00",
    "departure_at": "2026-11-28T02:38:09.023315+00:00",
    "valid_from": "2026-11-27T23:08:09.023315+00:00",
    "valid_until": "2026-11-28T03:08:09.023315+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": null,
    "decision_reason": "GUEST-01 synthetic reason",
    "decided_at": null,
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:33:09.033502+00:00",
    "version": 2,
    "guest_user_id": "ae191f89-ad02-400f-83ea-d439746db2a9",
    "guest_name": "Listed e708cc",
    "guest_id": "GUEST-SCXSEUGKEZ",
    "email": "person12@example.invalid",
    "phone": "+63 900 000 0000",
    "organization": null,
    "plate_is_campus_vehicle": false,
    "history": [
      {
        "at": "2026-11-27T23:33:09.033502+00:00",
        "action": "created",
        "from": null,
        "to": "pending",
        "reason": null
      },
      {
        "at": "2026-11-27T23:33:09.204121+00:00",
        "action": "cancelled",
        "from": "pending",
        "to": "cancelled",
        "reason": "GUEST-01 synthetic reason"
      }
    ],
    "overdue": false,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guest-visits/{visit_id}/regenerate-code`

Regenerate (admin guest visits)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/guest-visits/{visit_id}/regenerate-code HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "d29bcdee-1b90-4107-91f6-eb4f18449164",
    "status": "approved",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:10.465383+00:00",
    "departure_at": "2026-11-28T02:38:10.465383+00:00",
    "valid_from": "2026-11-27T23:08:10.465383+00:00",
    "valid_until": "2026-11-28T03:08:10.465383+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "car",
      "plate": "GS20F9AF",
      "details": "white sedan"
    },
    "decision_reason": null,
    "decided_at": "2026-11-27T23:33:10.501245+00:00",
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:33:10.475490+00:00",
    "version": 3,
    "guest_user_id": "460e2e49-20dc-4e8e-bdbc-c3d2bd2f4ff5",
    "guest_name": "Synthetic Guest",
    "guest_id": "GUEST-6GJGNMGNT7",
    "email": "person13@example.invalid",
    "phone": "+63 900 000 0000",
    "organization": null,
    "plate_is_campus_vehicle": false,
    "history": [
      {
        "at": "2026-11-27T23:33:10.475490+00:00",
        "action": "created",
        "from": null,
        "to": "pending",
        "reason": null
      },
      {
        "at": "2026-11-27T23:33:10.501245+00:00",
        "action": "approved",
        "from": "pending",
        "to": "approved",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guest-visits/{visit_id}/reject`

Reject (admin guest visits)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | maxLength 600 |

Example request:

```http
POST /api/v1/admin/guest-visits/{visit_id}/reject HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Host is away that day"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "5372e2a5-be2a-435c-a094-b73ccb2dee09",
    "status": "rejected",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:37:55.351605+00:00",
    "departure_at": "2026-11-28T02:37:55.351605+00:00",
    "valid_from": "2026-11-27T23:07:55.351605+00:00",
    "valid_until": "2026-11-28T03:07:55.351605+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": null,
    "decision_reason": "Host is away that day",
    "decided_at": "2026-11-27T23:32:55.382399+00:00",
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:32:55.361638+00:00",
    "version": 2,
    "guest_user_id": "99a2e2cc-d542-4b1d-b0d3-e142c2f89c5d",
    "guest_name": "Synthetic Guest",
    "guest_id": "GUEST-X2TGZ5D6SX",
    "email": "person14@example.invalid",
    "phone": "+63 900 000 0000",
    "organization": null,
    "plate_is_campus_vehicle": false,
    "history": [
      {
        "at": "2026-11-27T23:32:55.361638+00:00",
        "action": "created",
        "from": null,
        "to": "pending",
        "reason": null
      },
      {
        "at": "2026-11-27T23:32:55.382399+00:00",
        "action": "rejected",
        "from": "pending",
        "to": "rejected",
        "reason": "Host is away that day"
      }
    ],
    "overdue": false,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `REASON_REQUIRED`, `VISIT_NOT_PENDING`.


## admin-guests

### `GET /api/v1/admin/guests`

List guests (admin guests)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 100}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/guests HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 1864,
    "limit": 25,
    "offset": 0,
    "users": [
      {
        "user_id": "64bad420-5629-4e70-a400-17035813ef0d",
        "university_id": "guest-cewruumdns",
        "full_name": "Synthetic Guest",
        "role": "guest",
        "email": "a***@example.invalid",
        "email_verified": false,
        "building_id": null,
        "display_code": "G-64BAD42056294E70A400",
        "status": "active",
        "status_reason": null,
        "created_at": "2026-11-27T23:33:03.851129+00:00",
        "password_set_at": "example passphrase only"
      },
      {
        "user_id": "17cb5572-760f-4df2-b315-46235a13d654",
        "university_id": "guest-4d3372mvat",
        "full_name": "Synthetic Guest",
        "role": "guest",
        "email": "a***@example.invalid",
        "email_verified": false,
        "building_id": null,
        "display_code": "G-17CB5572760F4DF2B315",
        "status": "active",
        "status_reason": null,
        "created_at": "2026-11-27T23:33:01.451802+00:00",
        "password_set_at": "example passphrase only"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "e22c93e3-44c6-4b82-8301-02d97516ac9d",
    "timestamp": "2026-11-27T23:33:05.675787Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/guests/{user_id}`

Read guest (admin guests)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/guests/{user_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "2ff12f6a-f443-4566-a701-1a6213a61e13",
    "university_id": "guest-uwsk5qwem8",
    "full_name": "Masked Guest 7dc107",
    "role": "guest",
    "email": "person6@example.invalid",
    "email_verified": false,
    "building_id": null,
    "display_code": "G-2FF12F6AF4434566A701",
    "status": "active",
    "status_reason": null,
    "created_at": "2026-11-27T23:33:06.961568+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "5ae23a47-cbac-4c30-b56d-574189cf59fc",
    "timestamp": "2026-11-27T23:33:07.131829Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guests/{user_id}/activate`

Activate guest (admin guests)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/guests/{user_id}/activate HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "2ff12f6a-f443-4566-a701-1a6213a61e13",
    "university_id": "guest-uwsk5qwem8",
    "full_name": "Masked Guest 7dc107",
    "role": "guest",
    "email": "person6@example.invalid",
    "email_verified": false,
    "building_id": null,
    "display_code": "G-2FF12F6AF4434566A701",
    "status": "active",
    "status_reason": null,
    "created_at": "2026-11-27T23:33:06.961568+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "c5c9da72-8082-4af2-ae87-34e207b4945d",
    "timestamp": "2026-11-27T23:33:07.596221Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guests/{user_id}/deactivate`

Deactivate guest (admin guests)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 10; maxLength 500 |

Example request:

```http
POST /api/v1/admin/guests/{user_id}/deactivate HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Synthetic deactivation 3ca755"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "de8acf40-8dfe-4dc3-91e4-ca30167e98b4",
    "university_id": "guest-xjjvvw8xx2",
    "full_name": "Synthetic Guest",
    "role": "guest",
    "email": "person15@example.invalid",
    "email_verified": false,
    "building_id": null,
    "display_code": "G-DE8ACF408DFE4DC391E4",
    "status": "deactivated",
    "status_reason": "Synthetic deactivation 3ca755",
    "created_at": "2026-11-27T23:42:05.620642+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "1eb16ad2-6bb9-4478-af45-2d787f7b21d6",
    "timestamp": "2026-11-27T23:42:05.852619Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/guests/{user_id}/suspend`

Suspend guest (admin guests)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 10; maxLength 500 |

Example request:

```http
POST /api/v1/admin/guests/{user_id}/suspend HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "GUEST-01 synthetic reason"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "2ff12f6a-f443-4566-a701-1a6213a61e13",
    "university_id": "guest-uwsk5qwem8",
    "full_name": "Masked Guest 7dc107",
    "role": "guest",
    "email": "person6@example.invalid",
    "email_verified": false,
    "building_id": null,
    "display_code": "G-2FF12F6AF4434566A701",
    "status": "suspended",
    "status_reason": "GUEST-01 synthetic reason",
    "created_at": "2026-11-27T23:33:06.961568+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "9b8f67c3-cb68-4b32-95a1-5d21cb2dbe5d",
    "timestamp": "2026-11-27T23:33:07.535615Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-history

### `GET /api/v1/admin/history`

Admin history: Filters: user_id, vehicle_id, lot, result, device, from, to, direction

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `user_id` | query | no | `{"anyOf": [{"type": "string", "format": "uuid"}, {"type": "null"}]}` |
| `vehicle_id` | query | no | `{"anyOf": [{"type": "string", "format": "uuid"}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 4}, {"type": "null"}]}` |
| `result` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `device` | query | no | `{"anyOf": [{"type": "string", "maxLength": 64}, {"type": "null"}]}` |
| `direction` | query | no | `{"anyOf": [{"enum": ["entry", "exit"], "type": "string"}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/history HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 2,
    "limit": 25,
    "offset": 0,
    "events": [
      {
        "attempt_id": "8ad02cd2-2eb2-4c5a-8ddd-d1d230fbf5f7",
        "occurred_at": "2026-11-27T23:34:20.652715+00:00",
        "direction": "entry",
        "vehicle_type": "car",
        "plate": "AC65EE83",
        "vehicle_id": "a289dbf5-521a-4532-bec4-0d22b43bb216",
        "gate_id": "P5G-c084d9d31e",
        "lane_id": "lane-1",
        "method": "plate + face",
        "result": "allowed",
        "reason_code": "ALL_CHECKS_PASSED",
        "reason": "All checks passed.",
        "decided_at": "2026-11-27T23:34:25.243977+00:00",
        "guard_reviewed": false,
        "passage": null,
        "passed_at": null,
        "lot_code": null,
        "space_code": null,
        "assignment_status": null,
        "user_id": "2725a416-e17d-4616-952e-038dab09eeae",
        "university_id": "p4stu-693bb88e-9f2368",
        "attributed_by": "decision",
        "initiator_device": "p5-lpr-c084d9d31e",
        "state": "authorization_allowed",
        "automated_decision": "allow",
        "automated_reason_code": "ALL_CHECKS_PASSED"
      },
      {
        "attempt_id": "b0466d55-926e-4221-81fe-6a39cbd88fa0",
        "occurred_at": "2026-11-27T23:34:19.944786+00:00",
        "direction": "entry",
        "vehicle_type": "car",
        "plate": "AC12D97D",
        "vehicle_id": "655ae251-a1d4-4d46-b030-2b97224ab7e5",
        "gate_id": "P5G-741fe09ff1",
        "lane_id": "lane-1",
        "method": "plate + face",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/history/denied`

Admin denied: The same, result = denied

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `user_id` | query | no | `{"anyOf": [{"type": "string", "format": "uuid"}, {"type": "null"}]}` |
| `vehicle_id` | query | no | `{"anyOf": [{"type": "string", "format": "uuid"}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 4}, {"type": "null"}]}` |
| `device` | query | no | `{"anyOf": [{"type": "string", "maxLength": 64}, {"type": "null"}]}` |
| `direction` | query | no | `{"anyOf": [{"enum": ["entry", "exit"], "type": "string"}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/history/denied HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 1,
    "limit": 25,
    "offset": 0,
    "events": [
      {
        "attempt_id": "b0466d55-926e-4221-81fe-6a39cbd88fa0",
        "occurred_at": "2026-11-27T23:34:19.944786+00:00",
        "direction": "entry",
        "vehicle_type": "car",
        "plate": "AC12D97D",
        "vehicle_id": "655ae251-a1d4-4d46-b030-2b97224ab7e5",
        "gate_id": "P5G-741fe09ff1",
        "lane_id": "lane-1",
        "method": "plate + face",
        "result": "denied",
        "reason_code": "VEHICLE_INACTIVE",
        "reason": "The vehicle is not approved yet or has been deactivated.",
        "decided_at": "2026-11-27T23:34:25.190476+00:00",
        "guard_reviewed": false,
        "passage": null,
        "passed_at": null,
        "lot_code": null,
        "space_code": null,
        "assignment_status": null,
        "user_id": "2725a416-e17d-4616-952e-038dab09eeae",
        "university_id": "p4stu-693bb88e-9f2368",
        "attributed_by": "plate",
        "initiator_device": "p5-lpr-741fe09ff1",
        "state": "authorization_denied",
        "automated_decision": "deny",
        "automated_reason_code": "VEHICLE_INACTIVE"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "91065176-2f78-4cc7-b5be-5daf87c177cb",
    "timestamp": "2026-11-27T23:34:25.824642Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/history/{attempt_id}`

Admin event (admin history)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `attempt_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/history/{attempt_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "attempt_id": "8ad02cd2-2eb2-4c5a-8ddd-d1d230fbf5f7",
    "occurred_at": "2026-11-27T23:34:20.652715+00:00",
    "direction": "entry",
    "vehicle_type": "car",
    "plate": "AC65EE83",
    "vehicle_id": "a289dbf5-521a-4532-bec4-0d22b43bb216",
    "gate_id": "P5G-c084d9d31e",
    "lane_id": "lane-1",
    "method": "plate + face",
    "result": "allowed",
    "reason_code": "ALL_CHECKS_PASSED",
    "reason": "All checks passed.",
    "decided_at": "2026-11-27T23:34:25.243977+00:00",
    "guard_reviewed": false,
    "passage": null,
    "passed_at": null,
    "lot_code": null,
    "space_code": null,
    "assignment_status": null,
    "user_id": "2725a416-e17d-4616-952e-038dab09eeae",
    "university_id": "p4stu-693bb88e-9f2368",
    "attributed_by": "decision",
    "initiator_device": "p5-lpr-c084d9d31e",
    "state": "authorization_allowed",
    "automated_decision": "allow",
    "automated_reason_code": "ALL_CHECKS_PASSED"
  },
  "error": null,
  "meta": {
    "request_id": "8ef874a7-e2a5-453f-9f3f-ade86092e661",
    "timestamp": "2026-11-27T23:34:25.845006Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-parking

### `GET /api/v1/admin/parking/assignments`

List assignments: Filters: status, lot

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 4}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 200, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/parking/assignments HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 1,
    "limit": 50,
    "offset": 0,
    "assignments": [
      {
        "assignment_id": "e4b4b7bf-2cc2-4f45-8829-9c826c8511f1",
        "status": "held",
        "lot_code": "B8",
        "space_code": "B-PC1FA34A24",
        "university_id": "p4stu-c87cae19-301dc2",
        "role": "student",
        "plate": "PC7658E4",
        "vehicle_type": "car",
        "created_at": "2026-11-27T23:36:39.352019+00:00",
        "expires_at": "2026-11-27T23:46:39.352019+00:00",
        "released_at": null,
        "visit_active": false
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "372ee803-3d18-45b6-8e4c-cb41c296472b",
    "timestamp": "2026-11-27T23:36:39.393059Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/parking/assignments/{assignment_id}/reassign`

Reassign (admin parking)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `assignment_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/parking/assignments/{assignment_id}/reassign HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Slot under maintenance"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "released": {
      "assignment_id": "e4b4b7bf-2cc2-4f45-8829-9c826c8511f1",
      "status": "released",
      "lot_code": "B8",
      "space_code": "B-PC1FA34A24",
      "university_id": "p4stu-c87cae19-301dc2",
      "role": "student",
      "plate": "PC7658E4",
      "vehicle_type": "car",
      "created_at": "2026-11-27T23:36:39.352019+00:00",
      "expires_at": null,
      "released_at": "2026-11-27T23:36:39.434108+00:00",
      "visit_active": false
    },
    "new_assignment": {
      "assignment_id": "3dc7d6f4-c275-44bb-aa75-4bb09aedf5f1",
      "status": "held",
      "lot_code": "B8",
      "space_code": "B-PC6F8A016B",
      "university_id": "p4stu-c87cae19-301dc2",
      "role": "student",
      "plate": "PC7658E4",
      "vehicle_type": "car",
      "created_at": "2026-11-27T23:36:39.434108+00:00",
      "expires_at": "2026-11-27T23:46:39.352019+00:00",
      "released_at": null,
      "visit_active": false
    }
  },
  "error": null,
  "meta": {
    "request_id": "5b593a1b-e081-4711-9bd1-f53f073a5062",
    "timestamp": "2026-11-27T23:36:39.454614Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `ASSIGNMENT_NOT_LIVE`.

### `POST /api/v1/admin/parking/assignments/{assignment_id}/release`

Release (admin parking)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `assignment_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/parking/assignments/{assignment_id}/release HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Test cleanup"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "released": {
      "assignment_id": "6009e530-ae23-4c48-a02b-5cfc52a80616",
      "status": "released",
      "lot_code": "B2",
      "space_code": "B-X12B98F4D",
      "university_id": "p4stu-693bb88e-9f2368",
      "role": "student",
      "plate": "AC65EE83",
      "vehicle_type": "car",
      "created_at": "2026-11-27T23:34:25.845006+00:00",
      "expires_at": null,
      "released_at": "2026-11-27T23:34:25.913063+00:00",
      "visit_active": false
    },
    "new_assignment": null
  },
  "error": null,
  "meta": {
    "request_id": "7d7ad807-8979-4256-b90d-0f685470fad8",
    "timestamp": "2026-11-27T23:34:25.923272Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/parking/conflicts`

Conflicts (admin parking)

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/parking/conflicts HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "conflicts": [
      {
        "kind": "slot_unavailable",
        "assignment_ids": [
          "bdb124ab-cca6-4c83-93b2-b395bf3ce491"
        ],
        "lot_code": "B3",
        "space_code": "C-P721B95210",
        "status": "assigned"
      },
      {
        "kind": "slot_unavailable",
        "assignment_ids": [
          "79f7935d-048a-498a-b8fd-05fb1e0396bd"
        ],
        "lot_code": "B3",
        "space_code": "C-P7421CEBEA",
        "status": "assigned"
      }
    ],
    "rules_version": 0
  },
  "error": null,
  "meta": {
    "request_id": "a683734c-1498-40ed-b504-730d192cf329",
    "timestamp": "2026-11-27T23:36:39.413473Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/parking/lots`

List lots: Lots with kind, status, capacity, counts

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/parking/lots HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lots": [
      {
        "lot_code": "B1",
        "name": "Lot B1",
        "kind": "sensed",
        "status": "open",
        "enabled": true,
        "capacity": null,
        "sensed": true,
        "slots": 795,
        "active_slots": 0,
        "maintenance_slots": 0,
        "live_assignments": 1,
        "updated_at": null
      },
      {
        "lot_code": "B2",
        "name": "Lot B2",
        "kind": "sensed",
        "status": "open",
        "enabled": true,
        "capacity": null,
        "sensed": true,
        "slots": 3479,
        "active_slots": 0,
        "maintenance_slots": 0,
        "live_assignments": 18,
        "updated_at": "2026-11-24T06:14:56.171573+00:00"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "336897bd-d201-4e5f-8732-0da4e963a314",
    "timestamp": "2026-11-27T23:36:37.588085Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/parking/lots`

Create lot: Create {lot_code B1-B9, name, kind?, status?, capacity?}

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `lot_code` | string | yes | minLength 1; maxLength 4 |
| `name` | string | yes | minLength 1; maxLength 80 |
| `kind` | string | no | one of `placeholder`, `overflow` |
| `status` | string | no | one of `open`, `closed`, `maintenance` |
| `capacity` | integer or null | no |  |

Example request:

```http
POST /api/v1/admin/parking/lots HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "lot_code": "B9",
  "name": "Synthetic lot B9",
  "kind": "placeholder",
  "status": "maintenance",
  "capacity": 12
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lot_code": "B9",
    "name": "Synthetic lot B9",
    "kind": "placeholder",
    "status": "maintenance",
    "enabled": true,
    "capacity": 12,
    "sensed": false,
    "slots": 0,
    "active_slots": 0,
    "maintenance_slots": 0,
    "live_assignments": 0,
    "updated_at": "2026-11-27T23:36:37.886715+00:00"
  },
  "error": null,
  "meta": {
    "request_id": "bf7becf2-dee9-42f5-aa83-b7611beec893",
    "timestamp": "2026-11-27T23:36:37.917282Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CAPACITY_INVALID`, `LOT_CODE_INVALID`, `LOT_EXISTS`.

### `GET /api/v1/admin/parking/lots/{lot_code}`

Read lot (admin parking)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `lot_code` | path | yes | `{"type": "string"}` |

Example request:

```http
GET /api/v1/admin/parking/lots/{lot_code} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lot_code": "B1",
    "name": "Lot B1",
    "kind": "sensed",
    "status": "open",
    "enabled": true,
    "capacity": null,
    "sensed": true,
    "slots": 795,
    "active_slots": 50,
    "maintenance_slots": 0,
    "live_assignments": 1,
    "updated_at": null
  },
  "error": null,
  "meta": {
    "request_id": "87e84758-2249-4ce2-9b05-24a0e0d45c12",
    "timestamp": "2026-11-27T23:42:05.235638Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/parking/lots/{lot_code}/update`

Update lot (admin parking)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `lot_code` | path | yes | `{"type": "string"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `name` | string or null | no | minLength 1; maxLength 80 |
| `status` | string or null | no | one of `open`, `closed`, `maintenance` |
| `kind` | string or null | no | one of `placeholder`, `overflow` |
| `capacity` | integer or null | no |  |

Example request:

```http
POST /api/v1/admin/parking/lots/{lot_code}/update HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "kind": "placeholder"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lot_code": "B5",
    "name": "Lot B5 (overflow)",
    "kind": "placeholder",
    "status": "open",
    "enabled": true,
    "capacity": null,
    "sensed": false,
    "slots": 0,
    "active_slots": 0,
    "maintenance_slots": 0,
    "live_assignments": 0,
    "updated_at": null
  },
  "error": null,
  "meta": {
    "request_id": "8080558b-9a0d-4075-843f-2d7dc6900760",
    "timestamp": "2026-11-27T23:36:37.786371Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CAPACITY_NOT_FOR_SENSED_LOT`, `LOT_HAS_ACTIVE_ASSIGNMENTS`, `SENSED_LOT_PROTECTED`.

### `GET /api/v1/admin/parking/rules`

Get rules: Stored (or default) rules + defaults

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/parking/rules HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "version": 0,
    "source": "default",
    "updated_at": null,
    "rules": {
      "roles": {
        "administrator": {
          "eligible": true,
          "priority": 0,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
        "faculty": {
          "eligible": true,
          "priority": 1,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
        "guard": {
          "eligible": true,
          "priority": 2,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
        "guest": {
          "eligible": false,
          "priority": 9,
          "vehicle_types": []
        },
        "staff": {
          "eligible": true,
          "priority": 1,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/parking/rules`

Set rules (admin parking)

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `version` | integer | yes |  |
| `rules` | object | yes |  |

Example request:

```http
POST /api/v1/admin/parking/rules HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "version": 0,
  "rules": {
    "roles": {
      "administrator": {
        "eligible": true,
        "priority": 0,
        "vehicle_types": [
          "car",
          "motorcycle"
        ]
      },
      "faculty": {
        "eligible": true,
        "priority": 1,
        "vehicle_types": [
          "car",
          "motorcycle"
        ]
      },
      "guard": {
        "eligible": true,
        "priority": 2,
        "vehicle_types": [
          "car",
          "motorcycle"
        ]
      },
      "guest": {
        "eligible": false,
        "priority": 9,
        "vehicle_types": []
      },
      "staff": {
        "eligible": true,
        "priority": 1,
        "vehicle_types": [
          "car",
          "motorcycle"
        ]
      },
      "student": {
        "eligible": true,
        "priority": 3,
        "vehicle_types": [
  ... (shortened)
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "version": 0,
    "source": "default",
    "updated_at": null,
    "rules": {
      "roles": {
        "administrator": {
          "eligible": true,
          "priority": 0,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
        "faculty": {
          "eligible": true,
          "priority": 1,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
        "guard": {
          "eligible": true,
          "priority": 2,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
        "guest": {
          "eligible": false,
          "priority": 9,
          "vehicle_types": []
        },
        "staff": {
          "eligible": true,
          "priority": 1,
          "vehicle_types": [
            "car",
            "motorcycle"
          ]
        },
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `RULES_BREAK_ACTIVE_ASSIGNMENT`, `RULES_LOT_ACCESS`, `RULES_PRIORITY`, `RULES_ROLES`, `RULES_VERSION_CONFLICT`.

### `GET /api/v1/admin/parking/slot-table`

Slot table: LAYOUT-01: B1-B4 (lot, slot_id, type, pwd); format=csv|json

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `format` | query | no | `{"enum": ["csv", "json"], "type": "string", "default": "csv"}` |

Example request:

```http
GET /api/v1/admin/parking/slot-table HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "columns": [
      "lot",
      "slot_id"
    ],
    "slots": [
      {
        "lot": "B1",
        "slot_id": "L1",
        "type": "car",
        "pwd": false
      },
      {
        "lot": "B1",
        "slot_id": "L2",
        "type": "car",
        "pwd": false
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "7e9e7153-d895-4c16-b183-bb48f6f3dadb",
    "timestamp": "2026-11-27T23:34:27.431844Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/parking/slots`

List slots: Filters: lot, kind, state, category, sensed, q

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 4}, {"type": "null"}]}` |
| `kind` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `state` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `category` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `sensed` | query | no | `{"anyOf": [{"type": "boolean"}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 200, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/parking/slots HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 1,
    "limit": 50,
    "offset": 0,
    "slots": [
      {
        "space_id": "53662b15-d0bd-48e6-828e-64ee8c4b2b88",
        "space_code": "B-P9-A1",
        "label": "A1",
        "lot_code": "B9",
        "compatibility": "motorcycle_only",
        "state": "active",
        "category": "accessible",
        "sensed": false,
        "camera_bound": false,
        "physical_status": "available",
        "assignment": null,
        "on_map": false
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "05afce26-0ec3-4585-a235-0f3e04e1bcc4",
    "timestamp": "2026-11-27T23:36:38.119632Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/parking/slots`

Add slot: Add {lot_code, label, compatibility, category?}

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `lot_code` | string | yes | minLength 1; maxLength 4 |
| `label` | string | yes | minLength 1; maxLength 12 |
| `compatibility` | string | yes | one of `car_only`, `motorcycle_only` |
| `category` | string | no | one of `standard`, `accessible`, `ev_charging` |

Example request:

```http
POST /api/v1/admin/parking/slots HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "lot_code": "B9",
  "label": "a1",
  "compatibility": "car_only",
  "category": "accessible"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "space_id": "53662b15-d0bd-48e6-828e-64ee8c4b2b88",
    "space_code": "B-P9-A1",
    "label": "A1",
    "lot_code": "B9",
    "compatibility": "car_only",
    "state": "active",
    "category": "accessible",
    "sensed": false,
    "camera_bound": false,
    "physical_status": "available",
    "assignment": null,
    "on_map": false
  },
  "error": null,
  "meta": {
    "request_id": "5a0dc1ed-b81e-4a5c-a6b2-440851b46eec",
    "timestamp": "2026-11-27T23:36:38.026715Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `OVERFLOW_HAS_NO_SLOTS`, `SENSED_LOT_PROTECTED`, `SLOT_CODE_IN_USE`, `SLOT_LABEL_INVALID`.

### `GET /api/v1/admin/parking/slots/{space_id}`

Read slot (admin parking)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `space_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/parking/slots/{space_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "space_id": "30000000-0000-4000-8000-000000000321",
    "space_code": "B-P3-L10",
    "label": "L10",
    "lot_code": "B3",
    "compatibility": "car_only",
    "state": "inactive",
    "category": "accessible",
    "sensed": true,
    "camera_bound": false,
    "physical_status": "unknown",
    "assignment": null,
    "on_map": true
  },
  "error": null,
  "meta": {
    "request_id": "e9142d4f-58c1-4712-a724-5422fcce3eb3",
    "timestamp": "2026-11-27T23:36:37.610256Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/parking/slots/{space_id}/retire`

Retire slot (admin parking)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `space_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/parking/slots/{space_id}/retire HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Bay painted over"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "space_id": "53662b15-d0bd-48e6-828e-64ee8c4b2b88",
    "space_code": "B-P9-A1",
    "label": "A1",
    "lot_code": "B9",
    "compatibility": "motorcycle_only",
    "state": "inactive",
    "category": "accessible",
    "sensed": false,
    "camera_bound": false,
    "physical_status": "available",
    "assignment": null,
    "on_map": false
  },
  "error": null,
  "meta": {
    "request_id": "39f85aaa-d7b0-4913-ac2c-2aba7cad60d2",
    "timestamp": "2026-11-27T23:36:38.144454Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `REASON_REQUIRED`, `SENSED_SLOT_PROTECTED`, `SLOT_IN_USE`.

### `POST /api/v1/admin/parking/slots/{space_id}/update`

Update slot (admin parking)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `space_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `compatibility` | string or null | no | one of `car_only`, `motorcycle_only` |
| `category` | string or null | no | one of `standard`, `accessible`, `ev_charging` |
| `active` | boolean or null | no |  |
| `maintenance` | boolean or null | no |  |

Example request:

```http
POST /api/v1/admin/parking/slots/{space_id}/update HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "category": "accessible"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "space_id": "30000000-0000-4000-8000-000000000321",
    "space_code": "B-P3-L10",
    "label": "L10",
    "lot_code": "B3",
    "compatibility": "car_only",
    "state": "inactive",
    "category": "accessible",
    "sensed": true,
    "camera_bound": false,
    "physical_status": "unknown",
    "assignment": null,
    "on_map": true
  },
  "error": null,
  "meta": {
    "request_id": "f62ee72c-ed74-4475-a289-8191b97dbf27",
    "timestamp": "2026-11-27T23:36:37.663503Z",
    "contract_version": "1.1.0",
    "idempotent_replay": true
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `SENSED_SLOT_PROTECTED`, `SLOT_IN_USE`.


## admin-password-resets

### `GET /api/v1/admin/password-resets`

Reset approvals (admin password resets)

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/password-resets HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "approvals": [
      {
        "approval_required": true,
        "approval_id": "df3b1b02-b22c-4a78-a51e-d360fe656616",
        "target_user_id": "bbb87883-86c8-455e-902a-a29de0b2ac72",
        "requested_by_user_id": "092e1825-c090-42cf-97dd-72af079848e4",
        "status": "pending",
        "reason": "Administrator forgot the password",
        "created_at": "2026-11-27T23:30:07.974413+00:00",
        "expires_at": "2026-11-28T23:30:07.974413+00:00",
        "decided_by_user_id": null,
        "decided_at": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "85440bee-bb2e-4007-9724-cb6265433a61",
    "timestamp": "2026-11-27T23:30:08.110511Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/password-resets/{approval_id}/approve`

Approve reset (admin password resets)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `approval_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/password-resets/{approval_id}/approve HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "bbb87883-86c8-455e-902a-a29de0b2ac72",
    "status": "first_login",
    "sessions_revoked": 2,
    "first_login": {
      "state": "first_login",
      "expires_at": "2026-11-28T23:30:08.142859+00:00",
      "reason": "reset"
    },
    "approval_id": "df3b1b02-b22c-4a78-a51e-d360fe656616"
  },
  "error": null,
  "meta": {
    "request_id": "89ffc771-4050-40d7-a36a-dd86d4c86133",
    "timestamp": "2026-11-27T23:30:08.150260Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `SECOND_ADMINISTRATOR_REQUIRED`.

### `POST /api/v1/admin/password-resets/{approval_id}/cancel`

Cancel reset (admin password resets)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `approval_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/password-resets/{approval_id}/cancel HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "approval_required": true,
    "approval_id": "ca2b3ae1-9cd3-4eee-bfb6-f2aa7f60bce6",
    "target_user_id": "bbb87883-86c8-455e-902a-a29de0b2ac72",
    "requested_by_user_id": "7f02f5a6-9b6f-4654-a6ef-06f767fa0946",
    "status": "cancelled",
    "reason": "Cancelled request test",
    "created_at": "2026-11-27T23:30:08.435435+00:00",
    "expires_at": "2026-11-28T23:30:08.435435+00:00",
    "decided_by_user_id": "7f02f5a6-9b6f-4654-a6ef-06f767fa0946",
    "decided_at": "2026-11-27T23:30:08.451976+00:00"
  },
  "error": null,
  "meta": {
    "request_id": "ca78e7bf-3211-4b33-ad5e-eef2be19b862",
    "timestamp": "2026-11-27T23:30:08.451976Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-reports

### `GET /api/v1/admin/reports/access`

Report access (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/access HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "access",
    "title": "Access",
    "filters": {
      "from": "2026-10-28T23:36:42.962282+00:00",
      "to": "2026-11-27T23:36:42.962282+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:36:42.962282+00:00",
    "summary": {
      "totals": {
        "decisions": 4888,
        "allowed": 1584,
        "denied": 1255,
        "review": 2049
      },
      "passed": {
        "entry": 739,
        "exit": 629
      },
      "top_denial_reasons": [
        {
          "reason_code": "EVIDENCE_EXPIRED",
          "count": 625,
          "reason": "The attempt expired before a decision."
        },
        {
          "reason_code": "VEHICLE_INACTIVE",
          "count": 335,
          "reason": "The vehicle is not approved yet or has been deactivated."
        }
      ],
      "guard_reviews": {
        "approved": 337,
        "denied": 159,
        "total": 496
      }
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/cases`

Report cases (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/cases HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "cases",
    "title": "Review cases",
    "filters": {
      "from": "2026-11-25T23:32:55.657029+00:00",
      "to": "2026-11-29T23:32:55.657029+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:32:55.667410+00:00",
    "summary": {
      "raised": 1826,
      "resolved": 372,
      "expired": 1404,
      "open": 49,
      "claimed": 1,
      "average_resolve_seconds": 0.1,
      "by_kind": {
        "entry": 1036,
        "exit": 668,
        "held_slot": 122
      },
      "top_reasons": [
        {
          "reason": "EXIT_NO_ACTIVE_VISIT",
          "cases": 481
        },
        {
          "reason": "FACE_NOT_ENROLLED",
          "cases": 233
        }
      ]
    },
    "columns": [
      "period",
      "kind"
    ],
    "rows": [
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/devices`

Report devices (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/devices HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "devices",
    "title": "Devices and cameras",
    "filters": {
      "from": "2026-10-28T23:36:43.188700+00:00",
      "to": "2026-11-27T23:36:43.188700+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:36:43.188700+00:00",
    "summary": {
      "active_devices": 59882,
      "online_now": 0,
      "reporting_in_range": 8958,
      "with_heartbeats": 8,
      "offline_periods": 0,
      "offline_after_seconds": 60
    },
    "columns": [
      "producer_id",
      "device_kind"
    ],
    "rows": [
      {
        "producer_id": "acct02-gate-004e8cc85f",
        "device_kind": "synthetic_gate",
        "lot_code": null,
        "heartbeats": 0,
        "first_heartbeat": null,
        "last_heartbeat": null,
        "offline_periods": 0,
        "longest_offline_seconds": null,
        "uptime_pct": null,
        "events": 1
      },
      {
        "producer_id": "acct02-gate-012613fc1b",
        "device_kind": "synthetic_gate",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/exports`

List exports: Recent export jobs

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 20}` |

Example request:

```http
GET /api/v1/admin/reports/exports HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "exports": [
      {
        "export_id": "60a9ddce-64ea-4bd2-83e5-7ad8aeb06d2f",
        "report": "cases",
        "format": "csv",
        "status": "ready",
        "filters": {
          "to": "2026-11-27T23:32:55.810527+00:00",
          "lot": null,
          "from": "2026-10-28T23:32:55.810527+00:00",
          "role": null,
          "group": "day",
          "timezone": "Asia/Manila",
          "full_details": false,
          "vehicle_type": null,
          "exclude_test_data": false
        },
        "full_details": false,
        "row_count": 17,
        "file_name": "sentry-cases-20261127.csv",
        "created_at": "2026-11-27T23:32:55.810527+00:00",
        "finished_at": "2026-11-27T23:32:55.933741+00:00",
        "expires_at": "2026-11-28T23:32:55.810527+00:00",
        "expired": false,
        "failure_code": null,
        "downloads": 0,
        "download_url": "/api/v1/admin/reports/exports/60a9ddce-64ea-4bd2-83e5-7ad8aeb06d2f/download"
      },
      {
        "export_id": "3d5285d5-347a-4526-8f71-faebdf90f60b",
        "report": "access",
        "format": "csv",
        "status": "ready",
        "filters": {
          "to": "2026-11-27T23:36:59.413205+00:00",
          "lot": null,
          "from": "2026-11-20T23:36:59.403130+00:00",
          "role": null,
          "group": "day",
          "timezone": "Asia/Manila",
          "full_details": false,
          "vehicle_type": null,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/exports/{export_id}`

Export status (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `export_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/reports/exports/{export_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "export_id": "60a9ddce-64ea-4bd2-83e5-7ad8aeb06d2f",
    "report": "cases",
    "format": "csv",
    "status": "running",
    "filters": {
      "to": "2026-11-27T23:32:55.810527+00:00",
      "lot": null,
      "from": "2026-10-28T23:32:55.810527+00:00",
      "role": null,
      "group": "day",
      "timezone": "Asia/Manila",
      "full_details": false,
      "vehicle_type": null,
      "exclude_test_data": false
    },
    "full_details": false,
    "row_count": null,
    "file_name": null,
    "created_at": "2026-11-27T23:32:55.810527+00:00",
    "finished_at": null,
    "expires_at": "2026-11-28T23:32:55.810527+00:00",
    "expired": false,
    "failure_code": null,
    "downloads": 0,
    "download_url": null
  },
  "error": null,
  "meta": {
    "request_id": "4d3a9f29-9ede-4a7d-bf99-83d7b1f4f0bf",
    "timestamp": "2026-11-27T23:32:55.944190Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/exports/{export_id}/download`

Download (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `export_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/reports/exports/{export_id}/download HTTP/1.1
Authorization: Bearer <access token>
```

Response (200): a `text/csv` file.

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `EXPORT_EXPIRED`.

### `GET /api/v1/admin/reports/guards`

Report guards (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/guards HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "guards",
    "title": "Guards",
    "filters": {
      "from": "2026-10-28T23:36:43.043046+00:00",
      "to": "2026-11-27T23:36:43.043046+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:36:43.043046+00:00",
    "summary": {
      "guards_with_activity": 491,
      "claims": 660,
      "resolved": 615,
      "average_resolve_seconds": 0.1,
      "released_by_guard": 79,
      "force_released": 94,
      "expired": 98,
      "resolved_by_period": [
        {
          "period": "2026-11-23",
          "resolved": 24
        },
        {
          "period": "2026-11-24",
          "resolved": 124
        }
      ]
    },
    "columns": [
      "university_id",
      "full_name"
    ],
    "rows": [
      {
        "university_id": "p4gua-00a778ee-7807d2",
        "full_name": "Synthetic Seed",
        "claims": 0,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/guests`

Report guests (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/guests HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "guests",
    "title": "Guest visits",
    "filters": {
      "from": "2026-11-25T23:32:55.414610+00:00",
      "to": "2026-11-29T23:32:55.414610+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:32:55.433018+00:00",
    "summary": {
      "visits": 1723,
      "pending": 72,
      "approved": 370,
      "rejected": 157,
      "cancelled": 157,
      "expired": 967,
      "entered": 208,
      "by_car": 693,
      "by_motorcycle": 227,
      "on_foot": 803,
      "inside_now": 74,
      "inside_after_departure": 74,
      "average_stay_minutes": 133.6
    },
    "columns": [
      "period",
      "visits"
    ],
    "rows": [
      {
        "visits": 249,
        "pending": 0,
        "approved": 44,
        "rejected": 12,
        "cancelled": 18,
        "expired": 175,
        "entered": 44,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/parking`

Report parking (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/parking HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "parking",
    "title": "Parking use",
    "filters": {
      "from": "2026-10-28T23:36:42.731720+00:00",
      "to": "2026-11-27T23:36:42.731720+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:36:42.731720+00:00",
    "summary": {
      "history_since": "2026-01-05T00:00:00+00:00",
      "peak_hours": [
        {
          "hour": 19,
          "avg_occupied": 0.2
        },
        {
          "hour": 8,
          "avg_occupied": 0.1
        }
      ],
      "stays": {
        "count": 470,
        "average_minutes": 0.1,
        "longest_minutes": 0.1,
        "longest": [
          {
            "entered_at": "2026-11-23T15:07:11.647167+00:00",
            "exited_at": "2026-11-23T15:07:16.487912+00:00",
            "minutes": 0.1,
            "plate": "EX***",
            "vehicle_type": "car",
            "university_id": "p4stu-cfb0c286-a130ba",
            "lot_code": "B2"
          },
          {
            "entered_at": "2026-11-27T23:30:58.150949+00:00",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `DATE_FILTER`, `GROUP_FILTER`, `LOT_FILTER`.

### `GET /api/v1/admin/reports/presets`

Presets: Own presets

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/reports/presets HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "presets": [
      {
        "preset_id": "7641012b-b5ac-4e06-892f-322334c5beb8",
        "name": "REP01 weekly 8ea04b",
        "report": "access",
        "filters": {
          "group": "month"
        },
        "created_at": "2026-11-27T23:37:00.285480+00:00",
        "updated_at": "2026-11-27T23:37:00.322705+00:00"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "71b3a042-c913-40a4-bfd0-99ff12468b99",
    "timestamp": "2026-11-27T23:37:00.352551Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/reports/presets`

Save preset (admin reports)

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `name` | string | yes | minLength 1; maxLength 80 |
| `report` | string | yes | maxLength 16 |
| `filters` | object | yes |  |

Example request:

```http
POST /api/v1/admin/reports/presets HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "name": "Guests bb9141",
  "report": "guests",
  "filters": {
    "group": "week"
  }
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "preset_id": "1f00985d-a5ae-4eb2-bb85-912addec7ca5",
    "name": "Guests bb9141",
    "report": "guests",
    "filters": {
      "group": "week"
    },
    "created_at": "2026-11-27T23:32:55.636582+00:00",
    "updated_at": "2026-11-27T23:32:55.636582+00:00"
  },
  "error": null,
  "meta": {
    "request_id": "269414a6-efdc-4f3a-8a7f-e0a1905f39c5",
    "timestamp": "2026-11-27T23:32:55.654499Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `GROUP_FILTER`, `PRESET_FULL_DETAILS`.

### `POST /api/v1/admin/reports/presets/{preset_id}/delete`

Delete preset (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `preset_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/reports/presets/{preset_id}/delete HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "preset_id": "7641012b-b5ac-4e06-892f-322334c5beb8",
    "deleted": true
  },
  "error": null,
  "meta": {
    "request_id": "a8fb5de1-2268-4b9e-84d3-83dadce504b1",
    "timestamp": "2026-11-27T23:37:00.426592Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/rfid`

Report rfid (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/rfid HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "rfid",
    "title": "RFID tags",
    "filters": {
      "from": "2026-10-28T23:36:43.124759+00:00",
      "to": "2026-11-27T23:36:43.124759+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:36:43.124759+00:00",
    "summary": {
      "current_status": {
        "inactive": 84,
        "active": 1034,
        "revoked": 193
      },
      "in_range": {
        "registered": 983,
        "assigned": 67,
        "linked": 67,
        "replaced": 193,
        "reported_lost": 124,
        "deactivated": 99
      },
      "loss_reports_by_kind": {
        "damaged": 69,
        "lost": 124
      }
    },
    "columns": [
      "period",
      "registered"
    ],
    "rows": [
      {
        "period": "2026-11-24",
        "registered": 195,
        "assigned": 22,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/runs`

Runs: Run/export/download history (mine=true for own)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `mine` | query | no | `{"type": "boolean", "default": false}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 100000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/runs HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 57,
    "limit": 50,
    "offset": 0,
    "runs": [
      {
        "audit_id": "18c6add4-326f-4121-8ad5-a4ade8649f5f",
        "at": "2026-11-27T23:37:00.446451+00:00",
        "kind": "viewed",
        "report": "rfid",
        "by": "p4adm-8db93cbb-43e93d",
        "filters": {
          "to": "2026-11-27T23:37:00.446451+00:00",
          "lot": null,
          "from": "2026-10-28T23:37:00.446451+00:00",
          "role": null,
          "group": "day",
          "timezone": "Asia/Manila",
          "vehicle_type": null,
          "exclude_test_data": false
        },
        "row_count": 5,
        "format": null,
        "full_details": false
      },
      {
        "audit_id": "173a7871-a3bf-48d7-8081-d250a142c0cf",
        "at": "2026-11-27T23:36:59.474922+00:00",
        "kind": "exported",
        "report": "access",
        "by": "p4adm-8db93cbb-43e93d",
        "filters": {
          "to": "2026-11-27T23:36:59.413205+00:00",
          "lot": null,
          "from": "2026-11-20T23:36:59.403130+00:00",
          "role": null,
          "group": "day",
          "timezone": "Asia/Manila",
          "vehicle_type": null,
          "exclude_test_data": false
        },
        "row_count": 4888,
        "format": "csv",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/reports/users`

Report users (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/users HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "users",
    "title": "Users",
    "filters": {
      "from": "2026-10-28T23:36:42.417002+00:00",
      "to": "2026-11-27T23:36:42.417002+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:36:42.417002+00:00",
    "summary": {
      "by_role": {
        "student": 11389,
        "guest": 1921,
        "administrator": 2915,
        "guard": 2174,
        "staff": 758,
        "faculty": 1137
      },
      "by_status": {
        "suspended": 126,
        "pending": 1755,
        "deactivated": 54,
        "active": 17966,
        "no_account": 393
      },
      "total": 20294,
      "created_in_range": 20294,
      "activated_of_created": 18144,
      "activation_rate": 0.894,
      "pending": {
        "count": 1755,
        "average_hours": 45.1,
        "oldest_hours": 120.0,
        "by_age": {
          "under_1_day": 865,
          "1_to_3_days": 428,
          "3_to_7_days": 462,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `FULL_DETAILS_REASON_REQUIRED`.

### `GET /api/v1/admin/reports/vehicles`

Report vehicles (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `group` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `exclude_test_data` | query | no | `{"type": "boolean", "default": true}` |
| `full_details` | query | no | `{"type": "boolean", "default": false}` |
| `reason` | query | no | `{"anyOf": [{"type": "string", "maxLength": 500}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 500, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 1000000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reports/vehicles HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "report": "vehicles",
    "title": "Vehicles",
    "filters": {
      "from": "2026-10-28T23:36:42.551632+00:00",
      "to": "2026-11-27T23:36:42.551632+00:00",
      "group": "day",
      "lot": null,
      "role": null,
      "vehicle_type": null,
      "exclude_test_data": false,
      "timezone": "Asia/Manila"
    },
    "full_details": false,
    "generated_at": "2026-11-27T23:36:42.551632+00:00",
    "summary": {
      "by_type_and_status": {
        "motorcycle": {
          "pending": 212,
          "rejected": 77,
          "deactivated": 69,
          "approved": 1096,
          "unregistered": 130
        },
        "car": {
          "rejected": 112,
          "deactivated": 198,
          "approved": 1935,
          "unregistered": 3929,
          "pending": 391
        }
      },
      "in_range": {
        "registered": 3878,
        "approved": 3155,
        "rejected": 235,
        "deactivated": 267
      },
      "cars": 6565,
      "motorcycles": 1584
    },
    "columns": [
      "period",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/reports/{report}/export`

Export (admin reports)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `report` | path | yes | `{"enum": ["users", "vehicles", "parking", "access", "guards", "rfid", "devices",` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `format` | string | yes | one of `csv`, `pdf` |
| `from` | string or null | no | format date-time |
| `to` | string or null | no | format date-time |
| `group` | string or null | no | one of `day`, `week`, `month` |
| `lot` | string or null | no | maxLength 4 |
| `role` | string or null | no | maxLength 20 |
| `vehicle_type` | string or null | no | maxLength 12 |
| `exclude_test_data` | boolean | no |  |
| `full_details` | boolean | no |  |
| `reason` | string or null | no | maxLength 500 |
| `status` | string or null | no | maxLength 20 |

Example request:

```http
POST /api/v1/admin/reports/{report}/export HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "format": "csv",
  "exclude_test_data": false
}
```

Response (200): a `text/csv` file.

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `EXPORT_ROW_CAP_EXCEEDED`, `FULL_DETAILS_REASON_REQUIRED`.


## admin-reviews

### `GET /api/v1/admin/reviews/pending`

Pending reviews: Open/claimed cases and who holds them

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 100000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/reviews/pending HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 62,
    "limit": 50,
    "offset": 0,
    "reviews": [
      {
        "case_type": "slot",
        "case_id": "5bea13e8-7060-44b0-bb4a-39025c7b55e6",
        "kind": "held_slot",
        "reason": "HELD_SLOT_OCCUPIED",
        "lot_code": "B2",
        "status": "open",
        "raised_at": "2026-11-23T15:04:05+00:00",
        "age_seconds": 375968,
        "holder": null
      },
      {
        "case_type": "slot",
        "case_id": "4ed1aa2c-f75a-463c-95e5-45a166438956",
        "kind": "held_slot",
        "reason": "HELD_SLOT_OCCUPIED",
        "lot_code": "B2",
        "status": "open",
        "raised_at": "2026-11-23T15:04:15+00:00",
        "age_seconds": 375958,
        "holder": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "dc7b5a8a-165a-4fb1-a8a9-5b5834e84990",
    "timestamp": "2026-11-27T23:30:13.077189Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-rfid

### `GET /api/v1/admin/rfid`

List rfid: List + filters (status, user_id, q, limit, offset)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `user_id` | query | no | `{"anyOf": [{"type": "string", "format": "uuid"}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 100}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/rfid HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 1311,
    "limit": 100,
    "offset": 0,
    "credentials": [
      {
        "credential_id": "7c613cea-9ec4-498b-b408-e0158032b730",
        "status": "active",
        "counts_at_gate": true,
        "rfid_uid": "A1DBEAB5",
        "vehicle_id": "e2c561f4-0cfc-4334-ba9a-e440f775cafc",
        "vehicle_plate": null,
        "loss_kind": null,
        "replaced_by_id": null,
        "replaces_id": null,
        "created_at": "2026-11-27T23:31:37.081581+00:00",
        "revoked_at": null,
        "user_id": "661407ae-e105-453a-94fe-b76df0f8fdc8",
        "university_id": "a02sta-2d739383-e299ea",
        "holder_name": "Synthetic Employee",
        "tag_ref": "tag:ACCT02_C9F03E0B",
        "status_reason": null,
        "vehicle_display_code": "VEH-E2C561F40CFC4334"
      },
      {
        "credential_id": "0c3c35d7-8b6f-4299-97d5-4eddd446788e",
        "status": "active",
        "counts_at_gate": true,
        "rfid_uid": "6610DCAB",
        "vehicle_id": null,
        "vehicle_plate": null,
        "loss_kind": null,
        "replaced_by_id": null,
        "replaces_id": null,
        "created_at": "2026-11-27T23:30:25.200507+00:00",
        "revoked_at": null,
        "user_id": "d21d2d4a-f534-46d1-a427-7a22cd1d0448",
        "university_id": "p4stu-fe8b9bc4-3ca60a",
        "holder_name": "Synthetic Seed",
        "tag_ref": "tag:EXIT01_69DDF69C",
        "status_reason": null,
        "vehicle_display_code": null
      }
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/rfid`

Register rfid: Register {rfid_uid, user_id, vehicle_id?, tag_ref?}

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `rfid_uid` | string | yes | minLength 1; maxLength 40 |
| `user_id` | string | yes | format uuid |
| `vehicle_id` | string or null | no | format uuid |
| `tag_ref` | string or null | no | minLength 1; maxLength 81 |

Example request:

```http
POST /api/v1/admin/rfid HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "rfid_uid": "440246A8",
  "user_id": "116442ec-a8e7-4f0c-b5fa-a5394cd29027",
  "vehicle_id": "b9ae13f6-b723-41d7-b7c0-1a53c2e95e7b",
  "tag_ref": "tag:ACCT02_0B73AE0A"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credential_id": "cd3b71d5-c3a8-40f8-9f2c-4a128f008fbd",
    "status": "active",
    "counts_at_gate": true,
    "rfid_uid": "440246A8",
    "vehicle_id": "b9ae13f6-b723-41d7-b7c0-1a53c2e95e7b",
    "vehicle_plate": null,
    "loss_kind": null,
    "replaced_by_id": null,
    "replaces_id": null,
    "created_at": "2026-11-27T23:29:23.768767+00:00",
    "revoked_at": null,
    "user_id": "116442ec-a8e7-4f0c-b5fa-a5394cd29027",
    "university_id": "p4stu-4b7e9220-d8c553",
    "holder_name": "Synthetic Seed",
    "tag_ref": "tag:ACCT02_0B73AE0A",
    "status_reason": null,
    "vehicle_display_code": "VEH-B9AE13F6B72341D7"
  },
  "error": null,
  "meta": {
    "request_id": "39116070-73b3-4ebf-ac7f-a5f6d70e790b",
    "timestamp": "2026-11-27T23:29:23.811526Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `OWNER_INVALID`, `RFID_TAG_REF_IN_USE`, `RFID_UID_ALREADY_REGISTERED`, `RFID_UID_INVALID`, `TAG_REF_INVALID`.

### `GET /api/v1/admin/rfid/requests`

List requests: Link requests and lost/damaged reports (status filter)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/rfid/requests HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 122,
    "limit": 25,
    "offset": 0,
    "requests": [
      {
        "request_id": "5628ce0d-db70-47f2-870b-7c711144805c",
        "kind": "link",
        "status": "open",
        "user_id": "fb153652-37be-4d55-ac64-f8811c1413ae",
        "university_id": "p4stu-4b7e9220-a6f11c",
        "rfid_credential_id": null,
        "vehicle_id": "a5284ab5-519a-46dd-908b-0a82105ebb9f",
        "note": "Please issue a sticker tag",
        "created_at": "2026-11-27T23:29:38.215316+00:00",
        "resolved_at": null,
        "resolution": null
      },
      {
        "request_id": "76ac3960-10d9-4cf3-b424-fbd1c4704ca7",
        "kind": "link",
        "status": "open",
        "user_id": "b48567b5-24cc-4a27-b221-bd1fd8e4470e",
        "university_id": "p4stu-affad77c-3761e9",
        "rfid_credential_id": null,
        "vehicle_id": "aa095621-a254-4d81-8ede-3210f726c5ab",
        "note": "Please call me at a***@example.invalid",
        "created_at": "2026-11-27T15:35:44.324647+00:00",
        "resolved_at": null,
        "resolution": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "4e96150f-8c74-4607-afd6-2ac58849fd7d",
    "timestamp": "2026-11-27T23:29:38.265975Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/rfid/requests/{request_id}/close`

Close request (admin rfid)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `request_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `status` | string | yes | one of `resolved`, `declined` |
| `resolution` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/rfid/requests/{request_id}/close HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "status": "declined",
  "resolution": "Synthetic decline for the contract example"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "request_id": "270e52fe-5e19-408c-9fd2-505c5738a5ed",
    "kind": "link",
    "status": "declined",
    "user_id": "f0f91634-5bc1-456e-b438-63bec3963f21",
    "university_id": "p4stu-e2af3659-bf491e",
    "rfid_credential_id": null,
    "vehicle_id": "aece6050-92f2-4582-b140-e4d43172ad9c",
    "note": "Synthetic request",
    "created_at": "2026-11-27T23:42:05.370303+00:00",
    "resolved_at": "2026-11-27T23:42:05.409256+00:00",
    "resolution": "Synthetic decline for the contract example"
  },
  "error": null,
  "meta": {
    "request_id": "8f570b7c-ace8-483a-a1b0-1d5522295ff3",
    "timestamp": "2026-11-27T23:42:05.418797Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/rfid/{credential_id}`

Read rfid (admin rfid)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/rfid/{credential_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credential_id": "a7a7ff3c-6fd9-42fe-859e-053f0cbc4768",
    "status": "active",
    "counts_at_gate": true,
    "rfid_uid": "38997B75",
    "vehicle_id": null,
    "vehicle_plate": null,
    "loss_kind": null,
    "replaced_by_id": null,
    "replaces_id": null,
    "created_at": "2026-11-27T23:29:55.117316+00:00",
    "revoked_at": null,
    "user_id": "b1811046-3561-4273-b56b-f4bf4c1086aa",
    "university_id": "p4stu-4b7e9220-05851b",
    "holder_name": "Synthetic Seed",
    "tag_ref": "tag:ACCT02_D7B985CC",
    "status_reason": null,
    "vehicle_display_code": null
  },
  "error": null,
  "meta": {
    "request_id": "d551a0ca-a89a-4257-b8c2-6b732a25d0e4",
    "timestamp": "2026-11-27T23:29:55.280396Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/rfid/{credential_id}/activate`

Activate rfid (admin rfid)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/rfid/{credential_id}/activate HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credential_id": "56f425c6-7720-4ff5-8787-b2de0366c713",
    "status": "active",
    "counts_at_gate": true,
    "rfid_uid": "68C7ECD4",
    "vehicle_id": "1e33c85d-9e24-4f60-8775-132273898f9b",
    "vehicle_plate": null,
    "loss_kind": null,
    "replaced_by_id": null,
    "replaces_id": null,
    "created_at": "2026-11-27T23:37:16.749580+00:00",
    "revoked_at": null,
    "user_id": "523702fb-49ce-41fc-b17c-e2e9fcf26257",
    "university_id": "p4stu-5a2d7e41-383e9f",
    "holder_name": "Synthetic Seed",
    "tag_ref": "tag:ACCT02_7E72B569",
    "status_reason": null,
    "vehicle_display_code": "VEH-1E33C85D9E244F60"
  },
  "error": null,
  "meta": {
    "request_id": "2c46da2b-2a83-4208-9a6c-e8bc26f0f719",
    "timestamp": "2026-11-27T23:37:16.821152Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `RFID_REVOKED`.

### `GET /api/v1/admin/rfid/{credential_id}/activity`

Rfid activity: Reads of this tag from Phase 5 + Phase 6 decisions

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |
| `limit` | query | no | `{"type": "integer", "maximum": 200, "minimum": 1, "default": 50}` |

Example request:

```http
GET /api/v1/admin/rfid/{credential_id}/activity HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credential_id": "0a423941-eb20-4714-ab20-98834b1bcef9",
    "tag_ref": "tag:ACCT02_604B67F7",
    "events": [
      {
        "received_at": "2026-11-27T23:29:43.125133+00:00",
        "event_id": "6fefc302-3831-446a-b888-bcd08e439bc3",
        "repeat": false,
        "attempt_id": "f77f0f48-d286-44ff-8867-8aaf775948e9",
        "direction": "exit",
        "gate_id": "P5G-59a6e03aa9",
        "lane_id": "lane-x",
        "vehicle_type": "motorcycle",
        "attempt_state": "physical_passage_confirmed",
        "reader": "p5-rfid-59a6e03aa9",
        "decision": "allow",
        "reason_code": "ALL_CHECKS_PASSED",
        "decided_at": "2026-11-27T23:29:47.011765+00:00"
      },
      {
        "received_at": "2026-11-27T23:29:38.461777+00:00",
        "event_id": "4e682d96-329f-4d9d-bf3d-535d43b385be",
        "repeat": false,
        "attempt_id": "03e5d506-96ef-4f5a-89a4-76479260e258",
        "direction": "entry",
        "gate_id": "P5G-fd36cf60b8",
        "lane_id": "lane-1",
        "vehicle_type": "motorcycle",
        "attempt_state": "physical_passage_confirmed",
        "reader": "p5-rfid-fd36cf60b8",
        "decision": "allow",
        "reason_code": "ALL_CHECKS_PASSED",
        "decided_at": "2026-11-27T23:29:42.474689+00:00"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "751db8e5-f025-4dd8-978c-f37b69ec1074",
    "timestamp": "2026-11-27T23:29:47.189578Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/rfid/{credential_id}/assign`

Assign rfid (admin rfid)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `user_id` | string | yes | format uuid |

Example request:

```http
POST /api/v1/admin/rfid/{credential_id}/assign HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "user_id": "daf85445-00a8-4886-a6ca-dbdf36bcc426"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credential_id": "68b865f9-15b0-4b68-9128-8fad865e79de",
    "status": "active",
    "counts_at_gate": true,
    "rfid_uid": "0466EC5A",
    "vehicle_id": null,
    "vehicle_plate": null,
    "loss_kind": null,
    "replaced_by_id": null,
    "replaces_id": null,
    "created_at": "2026-11-27T23:29:54.059667+00:00",
    "revoked_at": null,
    "user_id": "daf85445-00a8-4886-a6ca-dbdf36bcc426",
    "university_id": "p4stu-4b7e9220-caf4a5",
    "holder_name": "Synthetic Seed",
    "tag_ref": "tag:ACCT02_89698125",
    "status_reason": null,
    "vehicle_display_code": null
  },
  "error": null,
  "meta": {
    "request_id": "8e6a5926-278d-4bb3-a417-46a594339ce1",
    "timestamp": "2026-11-27T23:29:54.738792Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/rfid/{credential_id}/deactivate`

Deactivate rfid (admin rfid)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/rfid/{credential_id}/deactivate HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Holder on leave this term"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credential_id": "d2fb5c8d-2c41-4341-aa3e-54996004bc50",
    "status": "inactive",
    "counts_at_gate": false,
    "rfid_uid": "8091EF9C",
    "vehicle_id": "7032dbb3-0f2d-4bb9-8da6-5e46d7dbc7d9",
    "vehicle_plate": null,
    "loss_kind": null,
    "replaced_by_id": null,
    "replaces_id": null,
    "created_at": "2026-11-27T23:29:47.932334+00:00",
    "revoked_at": null,
    "user_id": "59fc68cc-fa5a-40d6-9e8a-ac588c967c85",
    "university_id": "p4stu-4b7e9220-51b0fb",
    "holder_name": "Synthetic Seed",
    "tag_ref": "tag:ACCT02_278D0D0B",
    "status_reason": "Holder on leave this term",
    "vehicle_display_code": "VEH-7032DBB30F2D4BB9"
  },
  "error": null,
  "meta": {
    "request_id": "fd3d2601-3139-4961-b4d6-8cac459c307d",
    "timestamp": "2026-11-27T23:29:47.995936Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/rfid/{credential_id}/link`

Link rfid (admin rfid)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `vehicle_id` | string or null | yes | format uuid |

Example request:

```http
POST /api/v1/admin/rfid/{credential_id}/link HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "vehicle_id": "ab06a9e0-4287-43f8-9086-f425f4abc764"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credential_id": "68b865f9-15b0-4b68-9128-8fad865e79de",
    "status": "active",
    "counts_at_gate": true,
    "rfid_uid": "0466EC5A",
    "vehicle_id": "ab06a9e0-4287-43f8-9086-f425f4abc764",
    "vehicle_plate": null,
    "loss_kind": null,
    "replaced_by_id": null,
    "replaces_id": null,
    "created_at": "2026-11-27T23:29:54.059667+00:00",
    "revoked_at": null,
    "user_id": "185e93fa-b437-4654-985a-8fe7f986256f",
    "university_id": "p4stu-4b7e9220-ef0582",
    "holder_name": "Synthetic Seed",
    "tag_ref": "tag:ACCT02_89698125",
    "status_reason": null,
    "vehicle_display_code": "VEH-AB06A9E0428743F8"
  },
  "error": null,
  "meta": {
    "request_id": "a662e713-a28f-4ded-b1f7-5e98d0903422",
    "timestamp": "2026-11-27T23:29:54.482157Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `RFID_VEHICLE_ALREADY_LINKED`, `RFID_VEHICLE_NOT_MOTORCYCLE`, `RFID_VEHICLE_OWNER_MISMATCH`.

### `POST /api/v1/admin/rfid/{credential_id}/replace`

Replace rfid (admin rfid)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `rfid_uid` | string | yes | minLength 1; maxLength 40 |
| `kind` | string | yes | one of `lost`, `damaged` |
| `tag_ref` | string or null | no | minLength 1; maxLength 81 |

Example request:

```http
POST /api/v1/admin/rfid/{credential_id}/replace HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "rfid_uid": "1B15AE9A",
  "kind": "lost",
  "tag_ref": "tag:ACCT02_1A725FF2"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "revoked": {
      "credential_id": "3edcc111-c645-4396-a58b-1e9cfd13b5ab",
      "status": "revoked",
      "counts_at_gate": false,
      "rfid_uid": "1791D2AA",
      "vehicle_id": null,
      "vehicle_plate": null,
      "loss_kind": "lost",
      "replaced_by_id": "716e2d0d-ccfe-42fc-931d-57fb641750f0",
      "replaces_id": null,
      "created_at": "2026-11-27T23:29:47.683283+00:00",
      "revoked_at": "2026-11-27T23:29:47.806186+00:00",
      "user_id": "6981e6a5-e596-46d8-bf29-8b5fdde03808",
      "university_id": "p4stu-4b7e9220-7aca14",
      "holder_name": "Synthetic Seed",
      "tag_ref": "tag:ACCT02_D966BE33",
      "status_reason": "Replaced (lost)",
      "vehicle_display_code": null
    },
    "replacement": {
      "credential_id": "716e2d0d-ccfe-42fc-931d-57fb641750f0",
      "status": "active",
      "counts_at_gate": true,
      "rfid_uid": "1B15AE9A",
      "vehicle_id": "69a926c8-2fdb-45bf-a944-b5ff265547c1",
      "vehicle_plate": null,
      "loss_kind": null,
      "replaced_by_id": null,
      "replaces_id": "3edcc111-c645-4396-a58b-1e9cfd13b5ab",
      "created_at": "2026-11-27T23:29:47.806186+00:00",
      "revoked_at": null,
      "user_id": "6981e6a5-e596-46d8-bf29-8b5fdde03808",
      "university_id": "p4stu-4b7e9220-7aca14",
      "holder_name": "Synthetic Seed",
      "tag_ref": "tag:ACCT02_1A725FF2",
      "status_reason": null,
      "vehicle_display_code": "VEH-69A926C82FDB45BF"
    }
  },
  "error": null,
  "meta": {
    "request_id": "b04e8786-8620-4b89-a305-7c1b15183e68",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `RFID_REVOKED`.


## admin-settings

### `GET /api/v1/admin/settings`

Settings read: Current document, version, bounds, read-only config

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/settings HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "version": 301,
    "document": {
      "display": {
        "campus_name": "SENTRY Campus",
        "dashboard_refresh_seconds": 5,
        "timezone": "Asia/Manila",
        "default_map_lot": "B2"
      }
    },
    "updated_at": "2026-11-27T15:30:07.054212+00:00",
    "updated_by": "7525a312-177d-400a-b8da-b1970b28e185",
    "bounds": {
      "display.dashboard_refresh_seconds": [
        3,
        60
      ],
      "display.timezone": [
        "Asia/Manila",
        "UTC"
      ],
      "display.default_map_lot": [
        "B1-B9",
        null
      ]
    },
    "applies": {
      "display.campus_name": "live: the console on its next load",
      "display.dashboard_refresh_seconds": "live: the console on its next load",
      "display.timezone": "live: the console on its next load",
      "display.default_map_lot": "live: the console on its next load"
    },
    "read_only": {
      "note": "Set in environment config or reviewed Phase 4 code; not editable here.",
      "session_lifetimes": {
        "student": {
          "access_token_minutes": 15,
          "idle_hours": 24.0,
          "absolute_hours": 168.0
        },
        "faculty": {
          "access_token_minutes": 15,
          "idle_hours": 24.0,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/settings`

Settings save (admin settings)

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `version` | integer | yes |  |
| `change_id` | string | yes | format uuid |
| `changes` | object | yes |  |

Example request:

```http
POST /api/v1/admin/settings HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "version": 301,
  "change_id": "8cd12629-9246-403b-9f5b-30090b4d730f",
  "changes": {
    "display": {
      "dashboard_refresh_seconds": 7
    }
  }
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "version": 302,
    "document": {
      "display": {
        "campus_name": "SENTRY Campus",
        "dashboard_refresh_seconds": 7,
        "timezone": "Asia/Manila",
        "default_map_lot": "B2"
      }
    },
    "updated_at": "2026-11-27T23:30:16.630990+00:00",
    "updated_by": "ea7deb0d-e23b-4d5e-bbfb-ea158ff90ba2",
    "saved_version": 302,
    "changed_keys": [
      "EXAMPLE-OPAQUE-CHANGEDKEYS"
    ],
    "bounds": {
      "display.dashboard_refresh_seconds": [
        3,
        60
      ],
      "display.timezone": [
        "Asia/Manila",
        "UTC"
      ],
      "display.default_map_lot": [
        "B1-B9",
        null
      ]
    },
    "applies": {
      "display.campus_name": "live: the console on its next load",
      "display.dashboard_refresh_seconds": "live: the console on its next load",
      "display.timezone": "live: the console on its next load",
      "display.default_map_lot": "live: the console on its next load"
    },
    "read_only": {
      "note": "Set in environment config or reviewed Phase 4 code; not editable here.",
      "session_lifetimes": {
        "student": {
          "access_token_minutes": 15,
          "idle_hours": 24.0,
          "absolute_hours": 168.0
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `SETTINGS_VERSION_STALE`, `SETTING_OUT_OF_BOUNDS`, `SETTING_READ_ONLY`, `SETTING_UNKNOWN`.

### `GET /api/v1/admin/settings/history`

Settings history (admin settings)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 20}` |

Example request:

```http
GET /api/v1/admin/settings/history HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "versions": [
      {
        "version": 301,
        "saved_at": "2026-11-27T15:30:07.054212+00:00",
        "saved_by": "p4adm-ee715b07-e7559d",
        "changed_keys": [
          "EXAMPLE-OPAQUE-CHANGEDKEYS"
        ]
      },
      {
        "version": 300,
        "saved_at": "2026-11-27T15:30:06.817401+00:00",
        "saved_by": "p4adm-ee715b07-e7559d",
        "changed_keys": [
          "EXAMPLE-OPAQUE-CHANGEDKEYS"
        ]
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "870a5b46-1f4d-4b6d-a46c-39b7172aa10f",
    "timestamp": "2026-11-27T23:30:13.112788Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-system

### `GET /api/v1/admin/system/dead-letters`

Dead letters: Handoffs over the delivery limit (FACE-01)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 100000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/system/dead-letters HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 619,
    "limit": 50,
    "offset": 0,
    "dead_letters": [
      {
        "handoff_id": "1fc50270-2c85-5911-bab2-b589fe8ebb87",
        "attempt_id": "bbcdbcc3-286b-4f4d-b26a-51ae3adbc4a7",
        "direction": "entry",
        "gate_id": "P5G-c45d695d48",
        "attempt_state": "identity_verification_pending",
        "delivery_count": 5,
        "finalized_at": "2026-11-27T15:26:35.038115+00:00",
        "dead_at": "2026-11-27T15:32:32.554426+00:00"
      },
      {
        "handoff_id": "41f07d61-38e9-5169-88db-fcd6092fb46f",
        "attempt_id": "8abc5a00-6c47-419e-97b4-ca5a1898e19c",
        "direction": "entry",
        "gate_id": "P5G-e9c4c7f435",
        "attempt_state": "identity_verification_pending",
        "delivery_count": 5,
        "finalized_at": "2026-11-27T15:26:08.794203+00:00",
        "dead_at": "2026-11-27T15:32:32.554426+00:00"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "46c772ca-6418-4854-8104-738e978c11dd",
    "timestamp": "2026-11-27T23:31:09.988101Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/system/dead-letters/{handoff_id}/retry`

Dead letter retry (admin system)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `handoff_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/system/dead-letters/{handoff_id}/retry HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "FACE-01 synthetic retry"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "handoff_id": "4c5d2b1d-2adf-542c-831b-3c73a55e2ad2",
    "state": "queued",
    "delivery_count": 5
  },
  "error": null,
  "meta": {
    "request_id": "461ce131-8263-4da0-9b65-adbeaa6d0827",
    "timestamp": "2026-11-27T23:32:12.365914Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `REASON_REQUIRED`.

### `GET /api/v1/admin/system/devices`

Devices: Kind, status, q, limit, offset

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `kind` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 128}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 50}` |
| `offset` | query | no | `{"type": "integer", "maximum": 100000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/system/devices HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 66032,
    "limit": 50,
    "offset": 0,
    "offline_after_seconds": 60,
    "active_by_kind": {
      "synthetic_rfid": 12507,
      "synthetic_face": 12517,
      "synthetic_lpr": 21290,
      "face_camera": 412,
      "occupancy_camera": 14,
      "synthetic_gate": 12023,
      "lpr_camera": 2,
      "rfid_reader": 2,
      "gate_controller": 3
    },
    "devices": [
      {
        "producer_id": "p8t-occu-d7d8be25d9",
        "device_kind": "occupancy_camera",
        "gate_id": null,
        "lane_id": null,
        "direction": null,
        "lot_code": null,
        "active": false,
        "online": false,
        "status": "inactive",
        "last_seen_at": "2026-11-27T15:36:04+00:00",
        "seconds_since_seen": 28449,
        "last_heartbeat": {
          "status": "online",
          "occurred_at": "2026-11-27T15:36:04+00:00",
          "firmware_version": "p8t-fw-1",
          "last_error_code": null
        }
      },
      {
        "producer_id": "p9t-occu-85f574fa29",
        "device_kind": "occupancy_camera",
        "gate_id": null,
        "lane_id": null,
        "direction": null,
        "lot_code": null,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `STATUS_FILTER`.

### `GET /api/v1/admin/system/devices/{producer_id}`

Device: Heartbeats and recent events

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `producer_id` | path | yes | `{"type": "string"}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 20}` |

Example request:

```http
GET /api/v1/admin/system/devices/{producer_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "producer_id": "p9t-occu-5da4984626",
    "device_kind": "occupancy_camera",
    "gate_id": null,
    "lane_id": null,
    "direction": null,
    "lot_code": "B4",
    "active": true,
    "online": false,
    "status": "offline",
    "last_seen_at": "2026-11-27T23:29:12.424582+00:00",
    "seconds_since_seen": 65,
    "last_heartbeat": null,
    "heartbeats": [],
    "events": []
  },
  "error": null,
  "meta": {
    "request_id": "58fdfe3b-6a0c-4a1e-8ec9-1a402ea1e648",
    "timestamp": "2026-11-27T23:30:17.481090Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/system/email`

Email status: Resend status: provider, sender, allowlist size

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/system/email HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "provider": "console",
    "from_email": "a***@example.invalid",
    "allowed_recipients": 0,
    "note": "Only the allowlisted recipients can receive e-mail; the product itself sends none (scripts/dev_db/send_test_email.py sends one test message)."
  },
  "error": null,
  "meta": {
    "request_id": "6ae14a84-fe01-472c-81ba-5deda3f99493",
    "timestamp": "2026-11-27T23:30:13.486594Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/system/health`

Health: Database, runners' last run, queue backlogs

Auth: bearer, roles `administrator`.

Example request:

```http
GET /api/v1/admin/system/health HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "checked_at": "2026-11-27T23:30:13.507404+00:00",
    "database": {
      "ok": true,
      "latency_ms": 0.7
    },
    "runners": [
      {
        "runner": "finalizer",
        "last_started_at": "2026-11-27T15:36:14.764459+00:00",
        "last_finished_at": "2026-11-27T15:36:15.574189+00:00",
        "last_ok_at": "2026-11-27T15:36:15.574189+00:00",
        "last_error_at": null,
        "runs": 100,
        "last_counts": {
          "failed": 0,
          "not_due": 0,
          "examined": 0,
          "finalized": 0,
          "expired_closed": 0
        },
        "status": "ok",
        "running_since": null,
        "last_error_code": null,
        "consecutive_failures": 0,
        "next_due_at": "2026-11-27T15:36:20.667556+00:00",
        "owner": "Patrick:21556",
        "last_duration_ms": 953,
        "interval_seconds": 5,
        "enabled": true,
        "state": "stale"
      },
      {
        "runner": "assignment",
        "last_started_at": "2026-11-27T15:36:14.824486+00:00",
        "last_finished_at": "2026-11-27T15:36:15.604165+00:00",
        "last_ok_at": "2026-11-27T15:36:15.604165+00:00",
        "last_error_at": null,
        "runs": 49,
        "last_counts": {
          "held": 0,
          "failed": 0,
          "replay": 0,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## admin-users

### `GET /api/v1/admin/users`

List users: List + filters (role, status, q, limit, offset)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `role` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 100}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/users HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 17758,
    "limit": 25,
    "offset": 0,
    "users": [
      {
        "user_id": "58987593-07a4-4a10-8643-4f1447e327d6",
        "university_id": "p4stu-2161b50f-71a53e",
        "full_name": "Synthetic Seed",
        "role": "student",
        "email": null,
        "email_verified": false,
        "building_id": null,
        "display_code": "S-5898759307A44A108643",
        "status": "active",
        "status_reason": null,
        "created_at": "2026-11-27T23:28:44.730352+00:00",
        "password_set_at": "example passphrase only"
      },
      {
        "user_id": "0719c53b-6241-4425-94f3-0995cb6e4dd6",
        "university_id": "p4gua-2161b50f-08197a",
        "full_name": "Synthetic Seed",
        "role": "guard",
        "email": null,
        "email_verified": false,
        "building_id": null,
        "display_code": "S-0719C53B6241442594F3",
        "status": "active",
        "status_reason": null,
        "created_at": "2026-11-27T23:28:44.538755+00:00",
        "password_set_at": "example passphrase only"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "bac1c43a-1ed7-49c4-9a2a-50980e99e382",
    "timestamp": "2026-11-27T23:29:15.331570Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `STATUS_FILTER`.

### `POST /api/v1/admin/users`

Create user: Create any role but guest (ACCT-03: first-login state,

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `university_id` | string | yes | minLength 1; maxLength 128 |
| `email` | string | yes | minLength 3; maxLength 254 |
| `role` | string | yes | one of `student`, `faculty`, `staff`, `guard`, `administrator` |
| `full_name` | string | yes | minLength 1; maxLength 160 |
| `building_id` | string or null | no | format uuid |
| `face_enrollment` | object or null | no |  |
| `vehicle` | object or null | no |  |

Example request:

```http
POST /api/v1/admin/users HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "university_id": "ACCT-3DD3A8BBE2",
  "email": "person10@example.invalid",
  "role": "student",
  "full_name": "Synthetic Student 3dd3a8bbe2"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "83b153f5-1d65-49ef-bfe9-45359b124bd0",
    "university_id": "acct-3dd3a8bbe2",
    "full_name": "Synthetic Student 3dd3a8bbe2",
    "role": "student",
    "email": "person10@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-83B153F51D6549EFBFE9",
    "status": "first_login",
    "status_reason": null,
    "created_at": "2026-11-27T23:29:15.494334+00:00",
    "password_set_at": null,
    "first_login": {
      "state": "first_login",
      "expires_at": "2026-11-28T23:29:15.494334+00:00",
      "reason": "created"
    }
  },
  "error": null,
  "meta": {
    "request_id": "9314dbcc-3584-4ffd-bd5e-b1ac4792fb7f",
    "timestamp": "2026-11-27T23:29:15.522726Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CONSENT_REQUIRED`, `EMAIL_INVALID`, `EMAIL_IN_USE`, `FACE_DEVICE_INVALID`, `PLATE_ALREADY_REGISTERED`, `PLATE_INVALID`, `PLATE_NOT_USED_FOR_MOTORCYCLE`, `RFID_REQUIRED_FOR_MOTORCYCLE`, `RFID_UID_INVALID`, `UNIVERSITY_ID_INVALID`, `UNIVERSITY_ID_IN_USE`.

### `GET /api/v1/admin/users/{user_id}`

Read user: Read one

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/users/{user_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "f0f91634-5bc1-456e-b438-63bec3963f21",
    "university_id": "p4stu-e2af3659-bf491e",
    "full_name": "Synthetic Seed",
    "role": "student",
    "email": null,
    "email_verified": false,
    "building_id": null,
    "display_code": "S-F0F916345BC1456EB438",
    "status": "active",
    "status_reason": null,
    "created_at": "2026-11-27T23:41:34.805118+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "db9b068b-7b28-40b3-abdd-64dbd7802603",
    "timestamp": "2026-11-27T23:42:05.157830Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/users/{user_id}/activate`

Activate user: Lift a deactivation or suspension

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/admin/users/{user_id}/activate HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "9b5a8830-a4fb-4161-a998-979c1fe267ab",
    "university_id": "acct-65183d25a2",
    "full_name": "Synthetic Faculty 65183d25a2",
    "role": "faculty",
    "email": "person16@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-9B5A8830A4FB4161A998",
    "status": "active",
    "status_reason": null,
    "created_at": "2026-11-27T23:29:18.298260+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "fdf65fe1-5af4-41c8-a45b-715220616803",
    "timestamp": "2026-11-27T23:29:19.084770Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `ACCOUNT_PENDING_ACTIVATION`.

### `POST /api/v1/admin/users/{user_id}/deactivate`

Deactivate user (admin users)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 10; maxLength 500 |

Example request:

```http
POST /api/v1/admin/users/{user_id}/deactivate HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Synthetic deactivation for the test"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "9b5a8830-a4fb-4161-a998-979c1fe267ab",
    "university_id": "acct-65183d25a2",
    "full_name": "Synthetic Faculty 65183d25a2",
    "role": "faculty",
    "email": "person16@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-9B5A8830A4FB4161A998",
    "status": "deactivated",
    "status_reason": "Synthetic deactivation for the test",
    "created_at": "2026-11-27T23:29:18.298260+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "8939651e-7b86-4d67-99b6-99d28134984c",
    "timestamp": "2026-11-27T23:29:18.909375Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/admin/users/{user_id}/face`

Read: Status and history

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/users/{user_id}/face HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "5154e681-7f11-4e0a-9d47-de464e4fe673",
    "role": "student",
    "role_allowed": true,
    "mode": "mock",
    "status": "not_enrolled",
    "in_progress": false,
    "since": null,
    "history": []
  },
  "error": null,
  "meta": {
    "request_id": "f6176ef4-3b0b-47bc-af33-e90ce6ef3f3d",
    "timestamp": "2026-11-27T23:31:09.446581Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/users/{user_id}/face/re-enroll`

Re enroll: The same; the old template ends when the new one completes

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `consent_reference` | string or null | no | maxLength 100 |
| `consent_version` | string or null | no | maxLength 100 |
| `device` | string or null | no | maxLength 100 |

Example request:

```http
POST /api/v1/admin/users/{user_id}/face/re-enroll HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "consent_reference": "CONSENT-FORM-0001"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "enrollment_id": "96915e69-66ce-4d41-a6ef-819398ec3286",
    "state": "pending_capture",
    "device": null,
    "consent_reference": "CONSENT-FORM-0001",
    "consent_version": "unspecified",
    "consented_at": "2026-11-27T23:31:09.528090+00:00",
    "started_at": "2026-11-27T23:31:09.528090+00:00",
    "expires_at": "2026-11-28T23:31:09.528090+00:00",
    "completed_at": null,
    "closed_at": null,
    "reason_code": null,
    "template_id": null,
    "template_version": null,
    "template_status": null
  },
  "error": null,
  "meta": {
    "request_id": "a0c62c2b-e74b-4a25-9c2e-ffc4ca87f652",
    "timestamp": "2026-11-27T23:31:09.629397Z",
    "contract_version": "1.1.0",
    "idempotent_replay": true
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CONSENT_REQUIRED`, `NOT_ENROLLED`.

### `POST /api/v1/admin/users/{user_id}/face/start`

Start (admin users)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `consent_reference` | string or null | no | maxLength 100 |
| `consent_version` | string or null | no | maxLength 100 |
| `device` | string or null | no | maxLength 100 |

Example request:

```http
POST /api/v1/admin/users/{user_id}/face/start HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "consent_reference": "CONSENT-FORM-0001"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "enrollment_id": "96915e69-66ce-4d41-a6ef-819398ec3286",
    "state": "pending_capture",
    "device": null,
    "consent_reference": "CONSENT-FORM-0001",
    "consent_version": "unspecified",
    "consented_at": "2026-11-27T23:31:09.528090+00:00",
    "started_at": "2026-11-27T23:31:09.528090+00:00",
    "expires_at": "2026-11-28T23:31:09.528090+00:00",
    "completed_at": null,
    "closed_at": null,
    "reason_code": null,
    "template_id": null,
    "template_version": null,
    "template_status": null
  },
  "error": null,
  "meta": {
    "request_id": "232578f8-9611-4f4b-8e03-e7e3bf6c6091",
    "timestamp": "2026-11-27T23:31:09.548139Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `ACCOUNT_ON_HOLD`, `ALREADY_ENROLLED`, `CONSENT_REQUIRED`, `ENROLLMENT_IN_PROGRESS`, `FACE_DEVICE_INVALID`, `FACE_ROLE_NOT_ALLOWED`.

### `POST /api/v1/admin/users/{user_id}/face/withdraw`

Withdraw (admin users)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason_code` | string | yes | maxLength 100 |

Example request:

```http
POST /api/v1/admin/users/{user_id}/face/withdraw HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason_code": "USER_REQUEST"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "5154e681-7f11-4e0a-9d47-de464e4fe673",
    "role": "student",
    "role_allowed": true,
    "mode": "mock",
    "status": "not_enrolled",
    "in_progress": false,
    "since": null,
    "history": [
      {
        "enrollment_id": "96915e69-66ce-4d41-a6ef-819398ec3286",
        "state": "cancelled",
        "device": null,
        "consent_reference": "CONSENT-FORM-0001",
        "consent_version": "unspecified",
        "consented_at": "2026-11-27T23:31:09.528090+00:00",
        "started_at": "2026-11-27T23:31:09.528090+00:00",
        "expires_at": "2026-11-28T23:31:09.528090+00:00",
        "completed_at": null,
        "closed_at": "2026-11-27T23:31:09.731971+00:00",
        "reason_code": "USER_REQUEST",
        "template_id": null,
        "template_version": null,
        "template_status": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "6435db01-a870-445b-9c2f-eb4b174299c9",
    "timestamp": "2026-11-27T23:31:09.743600Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `NOT_ENROLLED`, `WITHDRAW_REASON_REQUIRED`.

### `GET /api/v1/admin/users/{user_id}/first-login`

First login state: First-login state

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/users/{user_id}/first-login HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "first_login": {
      "status": "locked",
      "reason": "created",
      "issued_at": "2026-11-27T23:30:06.694912+00:00",
      "expires_at": "2026-11-28T23:30:06.694912+00:00",
      "failed_attempts": 5,
      "locked_at": "2026-11-27T23:30:06.790511+00:00",
      "completed_at": null
    }
  },
  "error": null,
  "meta": {
    "request_id": "990b018a-6f04-4033-b5cc-d59f1ac1b7c4",
    "timestamp": "2026-11-27T23:30:06.828369Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/users/{user_id}/password-reset`

Password reset (admin users)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/users/{user_id}/password-reset HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Locked out at first login"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "8a94ca72-e31d-48bc-a773-4bd8862d9bf0",
    "status": "first_login",
    "sessions_revoked": 0,
    "first_login": {
      "state": "first_login",
      "expires_at": "2026-11-28T23:30:06.842116+00:00",
      "reason": "reset"
    }
  },
  "error": null,
  "meta": {
    "request_id": "9f53c7e1-3a92-41df-85ba-80edb9e23201",
    "timestamp": "2026-11-27T23:30:06.842116Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CANNOT_RESET_OWN_PASSWORD`, `RESET_APPROVAL_PENDING`.

### `GET /api/v1/admin/users/{user_id}/status`

User status: Pending / active / deactivated / suspended

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/users/{user_id}/status HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "83b153f5-1d65-49ef-bfe9-45359b124bd0",
    "university_id": "acct-3dd3a8bbe2",
    "role": "student",
    "status": "active",
    "status_reason": null,
    "email": "person10@example.invalid",
    "email_verified": true,
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "48e3d572-2085-4dd4-9419-a403a33e9c7c",
    "timestamp": "2026-11-27T23:29:15.863750Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/users/{user_id}/suspend`

Suspend user (admin users)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 10; maxLength 500 |

Example request:

```http
POST /api/v1/admin/users/{user_id}/suspend HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Synthetic suspension for the test"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "9b5a8830-a4fb-4161-a998-979c1fe267ab",
    "university_id": "acct-65183d25a2",
    "full_name": "Synthetic Faculty 65183d25a2",
    "role": "faculty",
    "email": "person16@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-9B5A8830A4FB4161A998",
    "status": "suspended",
    "status_reason": "Synthetic suspension for the test",
    "created_at": "2026-11-27T23:29:18.298260+00:00",
    "password_set_at": "example passphrase only"
  },
  "error": null,
  "meta": {
    "request_id": "f982fba1-7ed8-475d-870e-f24655fb46dd",
    "timestamp": "2026-11-27T23:29:18.728258Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CANNOT_HOLD_SELF`.

### `POST /api/v1/admin/users/{user_id}/update`

Update user: Edit full name, building, e-mail (before first login)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `full_name` | string or null | no | minLength 1; maxLength 160 |
| `email` | string or null | no | minLength 3; maxLength 254 |
| `building_id` | string or null | no | format uuid |

Example request:

```http
POST /api/v1/admin/users/{user_id}/update HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "full_name": "Synthetic Renamed Person"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "user_id": "bc32464b-d6d4-4a92-9261-38fcd67b30f8",
    "university_id": "acct-5025fadfab",
    "full_name": "Synthetic Renamed Person",
    "role": "student",
    "email": "person17@example.invalid",
    "email_verified": true,
    "building_id": null,
    "display_code": "U-BC32464BD6D44A929261",
    "status": "pending",
    "status_reason": null,
    "created_at": "2026-11-27T23:29:19.473899+00:00",
    "password_set_at": null
  },
  "error": null,
  "meta": {
    "request_id": "f14acbca-17c0-4c50-95e3-0df565c49556",
    "timestamp": "2026-11-27T23:29:19.562452Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `EMAIL_CHANGE_NEEDS_PENDING`.

### `POST /api/v1/admin/users/{user_id}/vehicles`

Add user vehicle: RULES-01: add an approved vehicle {vehicle_type, plate?

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `user_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `vehicle_type` | string | yes | one of `car`, `motorcycle` |
| `plate` | string or null | no | maxLength 30 |
| `rfid_uid` | string or null | no | maxLength 40 |
| `tag_ref` | string or null | no | maxLength 81 |

Example request:

```http
POST /api/v1/admin/users/{user_id}/vehicles HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "vehicle_type": "motorcycle",
  "rfid_uid": "32C39D3A",
  "tag_ref": "tag:ACCT02_C8C9A696"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicle_id": "a39131e1-ca75-4956-858c-0445311e11f0",
    "vehicle_type": "motorcycle",
    "plate": null,
    "status": "approved",
    "rfid": {
      "credential_id": "16983b09-23a7-4ed5-9b3a-fa67b6f097a5",
      "rfid_uid": "32C39D3A",
      "status": "active",
      "tag_ref": "tag:ACCT02_C8C9A696"
    }
  },
  "error": null,
  "meta": {
    "request_id": "49747703-e90c-498c-a4b3-3893fdb5ebe5",
    "timestamp": "2026-11-27T23:37:04.653862Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `OWNER_INVALID`, `PLATE_ALREADY_REGISTERED`, `PLATE_INVALID`, `PLATE_NOT_USED_FOR_MOTORCYCLE`, `RFID_REQUIRED_FOR_MOTORCYCLE`, `RFID_UID_ALREADY_REGISTERED`.


## admin-vehicles

### `GET /api/v1/admin/vehicles`

List vehicles: List + filters (status, vehicle_type, owner_user_id, q,

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `vehicle_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 30}, {"type": "null"}]}` |
| `owner_user_id` | query | no | `{"anyOf": [{"type": "string", "format": "uuid"}, {"type": "null"}]}` |
| `q` | query | no | `{"anyOf": [{"type": "string", "maxLength": 100}, {"type": "null"}]}` |
| `removal_requested` | query | no | `{"anyOf": [{"type": "boolean"}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/admin/vehicles HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 1,
    "limit": 25,
    "offset": 0,
    "vehicles": [
      {
        "vehicle_id": "473149bf-f1b6-4aae-9f12-dccca8303ad3",
        "display_code": "VEH-473149BFF1B64AAE",
        "vehicle_type": "car",
        "plate": "AC0AF151",
        "status": "approved",
        "counts_at_gate": true,
        "make": "Toyota",
        "model": "Vios",
        "color": "Black",
        "document": {
          "file_name": "OR-CR scan.pdf",
          "content_type": "application/pdf",
          "size_bytes": 182044,
          "sha256": "abababababababababababababababababababababababababababababababab"
        },
        "decision_reason": null,
        "decided_at": "2026-11-27T23:29:23.228853+00:00",
        "removal_requested_at": "2026-11-27T23:29:23.295948+00:00",
        "registered_at": "2026-11-27T23:29:22.954118+00:00",
        "rfid_credential_id": null,
        "rfid_status": null,
        "owner_user_id": "61ec11cd-8765-4604-8e89-d2b3574cc883",
        "owner_university_id": "p4stu-4b7e9220-3a01fe",
        "owner_name": "Synthetic Seed",
        "owner_role": "student",
        "managed": true,
        "vehicle_active": true
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "5acf4380-59ed-4f3e-8540-16f869893ce5",
    "timestamp": "2026-11-27T23:29:23.365316Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `STATUS_FILTER`.

### `GET /api/v1/admin/vehicles/{vehicle_id}`

Read vehicle (admin vehicles)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/admin/vehicles/{vehicle_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicle_id": "c5fe3d79-bdd1-4ac8-b0c8-0fb22957bbba",
    "display_code": "VEH-C5FE3D79BDD14AC8",
    "vehicle_type": "car",
    "plate": "ACB40230",
    "status": "pending",
    "counts_at_gate": false,
    "make": null,
    "model": null,
    "color": null,
    "document": null,
    "decision_reason": null,
    "decided_at": null,
    "removal_requested_at": null,
    "registered_at": "2026-11-27T23:29:22.139767+00:00",
    "rfid_credential_id": null,
    "rfid_status": null,
    "owner_user_id": "94445c74-7c3e-47fc-b7f4-33d6a37fca8e",
    "owner_university_id": "a02fac-4b7e9220-7aeca5",
    "owner_name": "Synthetic Employee",
    "owner_role": "faculty",
    "managed": true,
    "vehicle_active": false
  },
  "error": null,
  "meta": {
    "request_id": "c54ba60b-fc33-42d3-ab10-596fda02c3aa",
    "timestamp": "2026-11-27T23:29:22.424400Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/vehicles/{vehicle_id}/approve`

Approve vehicle (admin vehicles)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string or null | no | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/vehicles/{vehicle_id}/approve HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicle_id": "473149bf-f1b6-4aae-9f12-dccca8303ad3",
    "display_code": "VEH-473149BFF1B64AAE",
    "vehicle_type": "car",
    "plate": "AC0AF151",
    "status": "approved",
    "counts_at_gate": true,
    "make": "Toyota",
    "model": "Vios",
    "color": "Black",
    "document": {
      "file_name": "OR-CR scan.pdf",
      "content_type": "application/pdf",
      "size_bytes": 182044,
      "sha256": "abababababababababababababababababababababababababababababababab"
    },
    "decision_reason": null,
    "decided_at": "2026-11-27T23:29:23.228853+00:00",
    "removal_requested_at": null,
    "registered_at": "2026-11-27T23:29:22.954118+00:00",
    "rfid_credential_id": null,
    "rfid_status": null,
    "owner_user_id": "61ec11cd-8765-4604-8e89-d2b3574cc883",
    "owner_university_id": "p4stu-4b7e9220-3a01fe",
    "owner_name": "Synthetic Seed",
    "owner_role": "student",
    "managed": true,
    "vehicle_active": true
  },
  "error": null,
  "meta": {
    "request_id": "cd2eaa3b-524b-4e15-993b-06cd512c1336",
    "timestamp": "2026-11-27T23:29:23.253738Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `RFID_TAG_REQUIRED_FOR_APPROVAL`, `VEHICLE_OWNER_UNKNOWN`.

### `POST /api/v1/admin/vehicles/{vehicle_id}/deactivate`

Deactivate vehicle (admin vehicles)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/vehicles/{vehicle_id}/deactivate HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Sold by the owner"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicle_id": "b9ae13f6-b723-41d7-b7c0-1a53c2e95e7b",
    "display_code": "VEH-B9AE13F6B72341D7",
    "vehicle_type": "motorcycle",
    "plate": null,
    "status": "deactivated",
    "counts_at_gate": false,
    "make": null,
    "model": null,
    "color": null,
    "document": {
      "file_name": "OR-CR scan.pdf",
      "content_type": "application/pdf",
      "size_bytes": 182044,
      "sha256": "abababababababababababababababababababababababababababababababab"
    },
    "decision_reason": "Sold by the owner",
    "decided_at": "2026-11-27T23:29:23.891219+00:00",
    "removal_requested_at": null,
    "registered_at": "2026-11-27T23:29:23.706604+00:00",
    "rfid_credential_id": "cd3b71d5-c3a8-40f8-9f2c-4a128f008fbd",
    "rfid_status": "active",
    "owner_user_id": "116442ec-a8e7-4f0c-b5fa-a5394cd29027",
    "owner_university_id": "p4stu-4b7e9220-d8c553",
    "owner_name": "Synthetic Seed",
    "owner_role": "student",
    "managed": true,
    "vehicle_active": false
  },
  "error": null,
  "meta": {
    "request_id": "d83329d0-744c-4350-9107-beb81e3835fc",
    "timestamp": "2026-11-27T23:29:23.903430Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/admin/vehicles/{vehicle_id}/reject`

Reject vehicle (admin vehicles)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/vehicles/{vehicle_id}/reject HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "reason": "Registration papers unreadable"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicle_id": "28932794-1c57-486e-9b21-7975966c48b4",
    "display_code": "VEH-289327941C57486E",
    "vehicle_type": "motorcycle",
    "plate": null,
    "status": "rejected",
    "counts_at_gate": false,
    "make": null,
    "model": null,
    "color": null,
    "document": null,
    "decision_reason": "Registration papers unreadable",
    "decided_at": "2026-11-27T23:29:23.638118+00:00",
    "removal_requested_at": null,
    "registered_at": "2026-11-27T23:29:23.609684+00:00",
    "rfid_credential_id": null,
    "rfid_status": null,
    "owner_user_id": "116442ec-a8e7-4f0c-b5fa-a5394cd29027",
    "owner_university_id": "p4stu-4b7e9220-d8c553",
    "owner_name": "Synthetic Seed",
    "owner_role": "student",
    "managed": true,
    "vehicle_active": false
  },
  "error": null,
  "meta": {
    "request_id": "09109e55-95e5-4cb3-a112-67a872cd3685",
    "timestamp": "2026-11-27T23:29:23.646125Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `REASON_REQUIRED`, `VEHICLE_NOT_PENDING`.

### `POST /api/v1/admin/vehicles/{vehicle_id}/transfer`

Transfer vehicle (admin vehicles)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `owner_user_id` | string | yes | format uuid |
| `reason` | string | yes | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/admin/vehicles/{vehicle_id}/transfer HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "owner_user_id": "9181ced3-5dee-4ff3-8bfe-319a877047f8",
  "reason": "Sold to a colleague"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicle_id": "0b36f85b-da3f-4723-8fda-52f1dd198d31",
    "display_code": "VEH-0B36F85BDA3F4723",
    "vehicle_type": "motorcycle",
    "plate": null,
    "status": "approved",
    "counts_at_gate": false,
    "make": null,
    "model": null,
    "color": null,
    "document": null,
    "decision_reason": null,
    "decided_at": "2026-11-27T23:29:55.148160+00:00",
    "removal_requested_at": null,
    "registered_at": "2026-11-27T23:29:55.098552+00:00",
    "rfid_credential_id": null,
    "rfid_status": null,
    "owner_user_id": "9181ced3-5dee-4ff3-8bfe-319a877047f8",
    "owner_university_id": "a02fac-4b7e9220-88929f",
    "owner_name": "Synthetic Employee",
    "owner_role": "faculty",
    "managed": true,
    "vehicle_active": true
  },
  "error": null,
  "meta": {
    "request_id": "6a562e97-49cf-49b1-b59f-a931c7357fbe",
    "timestamp": "2026-11-27T23:29:55.188692Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `OWNER_INVALID`.

### `POST /api/v1/admin/vehicles/{vehicle_id}/update`

Admin edit vehicle (admin vehicles)

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `vehicle_type` | string or null | no | one of `car`, `motorcycle` |
| `plate` | string or null | no | minLength 1; maxLength 30 |
| `make` | string or null | no | maxLength 60 |
| `model` | string or null | no | maxLength 60 |
| `color` | string or null | no | maxLength 30 |

Example request:

```http
POST /api/v1/admin/vehicles/{vehicle_id}/update HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "color": "Blue"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicle_id": "081c4c51-edfb-4a66-972f-805af6965374",
    "display_code": "VEH-081C4C51EDFB4A66",
    "vehicle_type": "car",
    "plate": "ACD34E02",
    "status": "pending",
    "counts_at_gate": false,
    "make": null,
    "model": null,
    "color": "Blue",
    "document": null,
    "decision_reason": null,
    "decided_at": null,
    "removal_requested_at": null,
    "registered_at": "2026-11-27T23:42:05.256548+00:00",
    "rfid_credential_id": null,
    "rfid_status": null,
    "owner_user_id": "f0f91634-5bc1-456e-b438-63bec3963f21",
    "owner_university_id": "p4stu-e2af3659-bf491e",
    "owner_name": "Synthetic Seed",
    "owner_role": "student",
    "managed": true,
    "vehicle_active": false
  },
  "error": null,
  "meta": {
    "request_id": "3caacdb8-6221-4379-8a89-62cb114b0ab7",
    "timestamp": "2026-11-27T23:42:05.325780Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `PLATE_NOT_USED_FOR_MOTORCYCLE`, `PLATE_REQUIRED_FOR_CAR`, `RFID_TAG_REQUIRED_FOR_APPROVAL`.


## first-login

### `POST /api/v1/auth/first-login`

First login (first login)

Auth: public.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `university_id` | string | yes | minLength 1; maxLength 128 |
| `password` | string | yes | minLength 1; maxLength 128; format password |

Example request:

```http
POST /api/v1/auth/first-login HTTP/1.1
Content-Type: application/json

{
  "university_id": "ACCT-3DD3A8BBE2",
  "password": "example passphrase only"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "setup_ticket": "EXAMPLE-OPAQUE-SETUPTICKET",
    "expires_in": 600,
    "next": "POST /api/v1/auth/first-login/complete"
  },
  "error": null,
  "meta": {
    "request_id": "30dc0509-8f1d-4df8-a30e-7184c4a495af",
    "timestamp": "2026-11-27T23:29:15.654530Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 429 `RATE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `FIRST_LOGIN_EXPIRED`, `FIRST_LOGIN_LOCKED`.

### `POST /api/v1/auth/first-login/complete`

First login complete (first login)

Auth: public.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `setup_ticket` | string | yes | minLength 1; maxLength 64 |
| `new_password` | string | yes | minLength 1; maxLength 1024; format password |
| `repeat_password` | string | yes | minLength 1; maxLength 1024; format password |

Example request:

```http
POST /api/v1/auth/first-login/complete HTTP/1.1
Content-Type: application/json

{
  "setup_ticket": "EXAMPLE-OPAQUE-SETUPTICKET",
  "new_password": "example passphrase only",
  "repeat_password": "example passphrase only"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "university_id": "acct-3dd3a8bbe2",
    "password_set": true
  },
  "error": null,
  "meta": {
    "request_id": "bd13800b-a517-4ce3-b1a3-d998c1696337",
    "timestamp": "2026-11-27T23:29:15.820346Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 400 `FIRST_LOGIN_TICKET_INVALID`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 429 `RATE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `PASSWORDS_DIFFER`, `PASSWORD_REJECTED`, `PASSWORD_SAME_AS_GENERAL`.


## guard-guest-code

### `POST /api/v1/guard/guest-code/car-check`

Car check (guard guest code)

Auth: bearer, roles `administrator`, `guard`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `code` | string | yes | maxLength 600 |
| `id_checked` | boolean | yes |  |

Example request:

```http
POST /api/v1/guard/guest-code/car-check HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "code": "BSUAL-0000",
  "id_checked": false
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "04801df1-e2e5-4113-af79-f53fca444a9b",
    "guest_name": "Synthetic Guest",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:12.263870+00:00",
    "departure_at": "2026-11-28T02:38:12.263870+00:00",
    "valid_from": "2026-11-27T23:08:12.263870+00:00",
    "valid_until": "2026-11-28T03:08:12.263870+00:00",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "car",
      "plate": "GS45FFF0",
      "details": "white sedan"
    },
    "status": "approved",
    "gate_state": "not_entered",
    "entered_at": null,
    "car_checked": false,
    "overdue": false
  },
  "error": null,
  "meta": {
    "request_id": "617ffc32-2273-40cd-bfb3-b5e4c4cd7488",
    "timestamp": "2026-11-27T23:33:16.783267Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 429 `RATE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `GUEST_ALREADY_INSIDE`, `GUEST_NOT_A_CAR`, `GUEST_VISIT_OVER`.

### `POST /api/v1/guard/guest-code/lookup`

Lookup (guard guest code)

Auth: bearer, roles `administrator`, `guard`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `code` | string | yes | maxLength 600 |

Example request:

```http
POST /api/v1/guard/guest-code/lookup HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "code": "BSUAL-0000"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "d5ae43cf-d84c-417f-8bf4-fb9bd1cc5660",
    "guest_name": "Masked Guest 7dc107",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:07.427423+00:00",
    "departure_at": "2026-11-28T02:38:07.427423+00:00",
    "valid_from": "2026-11-27T23:08:07.427423+00:00",
    "valid_until": "2026-11-28T03:08:07.427423+00:00",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "car",
      "plate": "GS6FB1EE",
      "details": "white sedan"
    },
    "status": "approved",
    "gate_state": "not_entered",
    "entered_at": null,
    "car_checked": false,
    "overdue": false
  },
  "error": null,
  "meta": {
    "request_id": "d4fc1a93-d570-44f4-93dc-c2e15784ed38",
    "timestamp": "2026-11-27T23:33:07.617580Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 429 `RATE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `GUEST_ACCOUNT_NOT_ACTIVE`, `GUEST_CODE_REPLACED`, `GUEST_VISIT_CANCELLED`, `GUEST_VISIT_EXPIRED`, `GUEST_VISIT_NOT_STARTED`, `GUEST_VISIT_OVER`, `GUEST_VISIT_REJECTED`.

### `POST /api/v1/guard/guest-code/manual-entry`

Manual entry (guard guest code)

Auth: bearer, roles `administrator`, `guard`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `code` | string | yes | maxLength 600 |
| `id_checked` | boolean | yes |  |
| `plate` | string or null | no | maxLength 600 |

Example request:

```http
POST /api/v1/guard/guest-code/manual-entry HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "code": "BSUAL-0000",
  "id_checked": true,
  "plate": "gse12bce"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "286eba60-9af8-47b8-96dd-73040e0a9d72",
    "guest_name": "Synthetic Guest",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:39:03.916524+00:00",
    "departure_at": "2026-11-28T02:39:03.916524+00:00",
    "valid_from": "2026-11-27T23:09:03.916524+00:00",
    "valid_until": "2026-11-28T03:09:03.916524+00:00",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "motorcycle",
      "plate": "GSE12BCE",
      "details": null
    },
    "status": "approved",
    "gate_state": "inside",
    "entered_at": "2026-11-27T23:34:04.079969+00:00",
    "car_checked": false,
    "overdue": false
  },
  "error": null,
  "meta": {
    "request_id": "82d5a7b4-0d40-4313-8895-887330912a01",
    "timestamp": "2026-11-27T23:34:04.090121Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 429 `RATE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `GUEST_ALREADY_INSIDE`, `GUEST_CAR_USES_THE_GATE_CAMERA`, `GUEST_ID_NOT_CHECKED`, `GUEST_PLATE_MISMATCH`, `GUEST_VISIT_CANCELLED`.

### `POST /api/v1/guard/guest-code/mismatch`

Mismatch (guard guest code)

Auth: bearer, roles `administrator`, `guard`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `code` | string | yes | maxLength 600 |
| `reason` | string | yes | maxLength 600 |

Example request:

```http
POST /api/v1/guard/guest-code/mismatch HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "code": "BSUAL-0000",
  "reason": "Name does not match the ID"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "7db30947-4f92-4db6-95fc-0312e8237493",
    "guest_name": "Synthetic Guest",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:32.991008+00:00",
    "departure_at": "2026-11-28T02:38:32.991008+00:00",
    "valid_from": "2026-11-27T23:08:32.991008+00:00",
    "valid_until": "2026-11-28T03:08:32.991008+00:00",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "car",
      "plate": "GSB53128",
      "details": "white sedan"
    },
    "status": "approved",
    "gate_state": "not_entered",
    "entered_at": null,
    "car_checked": false,
    "overdue": false
  },
  "error": null,
  "meta": {
    "request_id": "fc0e8ca1-ac16-40f0-b03d-5d51119baa02",
    "timestamp": "2026-11-27T23:33:37.527750Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 429 `RATE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `GUEST_VISIT_OVER`.

### `GET /api/v1/guard/guest-visits/today`

Today (guard guest code)

Auth: bearer, roles `administrator`, `guard`.

Example request:

```http
GET /api/v1/guard/guest-visits/today HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "date": "2026-11-28",
    "visits": [
      {
        "visit_id": "6cebe063-3a92-471d-8705-94628980e698",
        "guest_name": "Synthetic Guest",
        "visit_date": "2026-11-25",
        "arrival_at": "2026-11-25T09:02:21.164819+00:00",
        "departure_at": "2026-11-25T09:05:21.164819+00:00",
        "valid_from": "2026-11-25T08:32:21.164819+00:00",
        "valid_until": "2026-11-25T09:35:21.164819+00:00",
        "host": "Registrar",
        "vehicle": {
          "vehicle_type": "car",
          "plate": "GSBDB882",
          "details": "white sedan"
        },
        "status": "approved",
        "gate_state": "inside",
        "entered_at": "2026-11-25T13:57:24.794432+00:00",
        "car_checked": true,
        "overdue": true
      },
      {
        "visit_id": "8122beaf-9e72-4559-a1f0-1ba3ee1c95c0",
        "guest_name": "Synthetic Guest",
        "visit_date": "2026-11-25",
        "arrival_at": "2026-11-25T09:03:46.352623+00:00",
        "departure_at": "2026-11-25T09:06:46.352623+00:00",
        "valid_from": "2026-11-25T08:33:46.352623+00:00",
        "valid_until": "2026-11-25T09:36:46.352623+00:00",
        "host": "Registrar",
        "vehicle": {
          "vehicle_type": "car",
          "plate": "GS0B62E0",
          "details": "white sedan"
        },
        "status": "approved",
        "gate_state": "inside",
        "entered_at": "2026-11-25T13:58:49.938460+00:00",
        "car_checked": true,
        "overdue": true
      }
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## member

### `GET /api/v1/me/face`

Mine: Own status: enrolled | not_enrolled | withdrawn

Auth: bearer, roles `administrator`, `faculty`, `guard`, `staff`, `student`.

Example request:

```http
GET /api/v1/me/face HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "status": "not_enrolled",
    "in_progress": false,
    "since": null
  },
  "error": null,
  "meta": {
    "request_id": "3f8a8826-3bcf-45f1-b874-937f203a97a5",
    "timestamp": "2026-11-27T23:31:10.081183Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/me/live-ticket`

Live ticket: Bearer (every role) -> {ticket, expires_in, protocol, path}: one use, 30 s

Auth: bearer, roles `administrator`, `faculty`, `guard`, `guest`, `staff`, `student`.

Example request:

```http
POST /api/v1/me/live-ticket HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "ticket": "EXAMPLE-OPAQUE-TICKET",
    "expires_in": 30.0,
    "protocol": "sentry.live.v1",
    "path": "/api/v1/ws/updates"
  },
  "error": null,
  "meta": {
    "request_id": "6f133117-fda9-4005-ace9-289783b07eb6",
    "timestamp": "2026-11-27T23:34:09.655202Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## access-decisions

### `POST /api/v1/access/handoffs/claim`

Claim: Administrator (Phase 4 RBAC)

Auth: bearer, roles `administrator`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `limit` | integer | no | minimum 1; maximum 20 |

Example request:

```http
POST /api/v1/access/handoffs/claim HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "limit": 20
}
```

Example response (200):

```json
{
  "ok": true,
  "data": [
    {
      "handoff_id": "5cea486e-75db-562f-b106-e00cbfcc00ac",
      "delivery_count": 3,
      "lease_until": "2026-11-27T23:30:31.370429+00:00",
      "canonical_access_attempt_id": "57bac464-c222-42a4-81d8-81ec626835bd",
      "workflow": "car_entry",
      "evidence_outcome": "UNCERTAIN"
    },
    {
      "handoff_id": "a25a060d-6364-5e4c-9119-ca335459827f",
      "delivery_count": 3,
      "lease_until": "2026-11-27T23:30:31.370429+00:00",
      "canonical_access_attempt_id": "edb26ad2-ae3b-49a0-a138-c3c0d508bbb5",
      "workflow": "car_entry",
      "evidence_outcome": "INCOMPLETE"
    }
  ],
  "error": null,
  "meta": {
    "request_id": "18789ba2-9b69-4caf-a645-d534451a9b16",
    "timestamp": "2026-11-27T23:29:31.443747Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/access/handoffs/{handoff_id}/decide`

Decide: Administrator

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `handoff_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `delivery_count` | integer | yes | minimum 1 |

Example request:

```http
POST /api/v1/access/handoffs/{handoff_id}/decide HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "delivery_count": 1
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "decision_id": "64e9a923-0a89-4a9c-bb14-46d07a254d80",
    "decision_event_id": "b5c6d182-2544-4fcc-b130-e42fe6d7723e",
    "handoff_id": "7b4a53c3-2185-5901-81f8-49321db59001",
    "canonical_access_attempt_id": "89ebe717-d367-4fca-bdd2-069eef36c540",
    "outcome": "deny",
    "reason_code": "VEHICLE_INACTIVE",
    "policy_revision": "p6dev-policy-v2",
    "acknowledged": true,
    "replay": false
  },
  "error": null,
  "meta": {
    "request_id": "b77551b5-1b93-4d6d-a91c-db388472dc04",
    "timestamp": "2026-11-27T23:29:31.582665Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/access/handoffs/{handoff_id}/release`

Release: Administrator

Auth: bearer, roles `administrator`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `handoff_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `delivery_count` | integer | yes | minimum 1 |

Example request:

```http
POST /api/v1/access/handoffs/{handoff_id}/release HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "delivery_count": 1
}
```

Example response (200):

```json
{
  "ok": true,
  "data": [
    {
      "handoff_id": "4c5d2b1d-2adf-542c-831b-3c73a55e2ad2",
      "delivery_count": 1,
      "lease_until": null,
      "canonical_access_attempt_id": "2fb83957-0d89-404f-aeeb-8b674408eba9",
      "workflow": "car_entry",
      "evidence_outcome": "UNCERTAIN"
    }
  ],
  "error": null,
  "meta": {
    "request_id": "6d97bd87-16b6-46ae-8a42-f7b015fcad99",
    "timestamp": "2026-11-27T23:32:11.982772Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/access/reviews`

Review: Guard or administrator

Auth: bearer, roles `guard`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `decision_event_id` | string | yes | format uuid |
| `action` | string | yes | one of `approve`, `deny` |
| `reason` | string | yes | minLength 10; maxLength 500 |

Example request:

```http
POST /api/v1/access/reviews HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "decision_event_id": "cfb5670f-9218-4158-822e-f9d3e70779fd",
  "action": "approve",
  "reason": "Synthetic guard checked the driver at the exit"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "review_id": "5c086432-3780-433b-a95b-3f53afe61b38",
    "decision_event_id": "4a49e9be-0ee7-41d3-a702-2086186463d6",
    "outcome": "allow"
  },
  "error": null,
  "meta": {
    "request_id": "8b15c37a-b2ae-4fea-a513-3af441080bf4",
    "timestamp": "2026-11-27T23:30:54.220336Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## parking

### `GET /api/v1/parking/lots/availability`

Availability: Per-lot availability counts (student/guard/administrator)

Auth: bearer, roles `administrator`, `faculty`, `guard`, `guest`, `staff`, `student`.

Example request:

```http
GET /api/v1/parking/lots/availability HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lots": [
      {
        "lot_code": "B1",
        "name": "Lot B1",
        "kind": "sensed",
        "status": "open",
        "total": 50,
        "total_car": 40,
        "total_motorcycle": 10,
        "available_car": 0,
        "available_motorcycle": 0,
        "held": 0,
        "assigned": 0,
        "reserved": 0,
        "occupied": 0,
        "unknown": 50,
        "maintenance": 0
      },
      {
        "lot_code": "B2",
        "name": "Lot B2",
        "kind": "sensed",
        "status": "open",
        "total": 27,
        "total_car": 22,
        "total_motorcycle": 5,
        "available_car": 0,
        "available_motorcycle": 0,
        "held": 0,
        "assigned": 2,
        "reserved": 0,
        "occupied": 0,
        "unknown": 25,
        "maintenance": 0
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "7ec44f00-cf42-4aa4-9e5b-e5bdd4a6306d",
    "timestamp": "2026-11-27T23:29:16.452982Z",
    "contract_version": "1.1.0",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`, `GUEST_PARKING_NOT_AVAILABLE`; 404 `RESOURCE_NOT_FOUND`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/parking/lots/{lot_code}/spaces`

Lot spaces: Per-slot status, no identities (guard/administrator)

Auth: bearer, roles `administrator`, `guard`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `lot_code` | path | yes | `{"type": "string"}` |

Example request:

```http
GET /api/v1/parking/lots/{lot_code}/spaces HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lot_code": "B2",
    "spaces": [
      {
        "space_code": "B-A2009F6C54",
        "compatibility": "motorcycle_only",
        "active": false,
        "maintenance": false,
        "physical_status": "available",
        "camera_offline": false,
        "observed_at": null,
        "assignment": null
      },
      {
        "space_code": "B-A200A521F8",
        "compatibility": "motorcycle_only",
        "active": false,
        "maintenance": false,
        "physical_status": "available",
        "camera_offline": false,
        "observed_at": null,
        "assignment": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "c7baa5c3-d2cc-4001-808b-d230e509b3ff",
    "timestamp": "2026-11-27T23:36:23.830067Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/parking/maps`

Maps: MAP-01: lots B1-B5 with map state and slot totals (as availability)

Auth: bearer, roles `administrator`, `faculty`, `guard`, `guest`, `staff`, `student`.

Example request:

```http
GET /api/v1/parking/maps HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lots": [
      {
        "lot_code": "B1",
        "name": "Lot B1",
        "kind": "sensed",
        "status": "open",
        "map": "available",
        "message": null,
        "total": 50,
        "available": 0,
        "occupied": 0,
        "unknown": 50
      },
      {
        "lot_code": "B2",
        "name": "Lot B2",
        "kind": "sensed",
        "status": "open",
        "map": "available",
        "message": null,
        "total": 27,
        "available": 0,
        "occupied": 0,
        "unknown": 27
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "10502dd5-2852-454c-82f1-7374a68f92ec",
    "timestamp": "2026-11-27T23:34:14.089348Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`, `GUEST_PARKING_NOT_AVAILABLE`; 404 `RESOURCE_NOT_FOUND`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/parking/maps/{lot_code}`

Lot map: MAP-01: one lot's layout + live slot status (as availability)

Auth: bearer, roles `administrator`, `faculty`, `guard`, `guest`, `staff`, `student`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `lot_code` | path | yes | `{"type": "string"}` |

Example request:

```http
GET /api/v1/parking/maps/{lot_code} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lot_code": "B2",
    "name": "Lot B2",
    "kind": "sensed",
    "status": "open",
    "map": "available",
    "message": null,
    "total": 27,
    "available": 0,
    "occupied": 0,
    "unknown": 27,
    "width": 258,
    "height": 284,
    "unit": "0.1 m",
    "slots": [
      {
        "space_code": "B-P2-L1",
        "label": "L1",
        "slot_id": "L1",
        "pwd": false,
        "kind": "car",
        "compatibility": "car_only",
        "category": "standard",
        "x": 10,
        "y": 250,
        "width": 50,
        "height": 24,
        "rotation": 90,
        "status": "unknown",
        "camera_offline": true,
        "active": true,
        "maintenance": false,
        "held": true
      },
      {
        "space_code": "B-P2-L10",
        "label": "L10",
        "slot_id": "L10",
        "pwd": false,
        "kind": "car",
        "compatibility": "car_only",
        "category": "standard",
        "x": 10,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`, `GUEST_PARKING_NOT_AVAILABLE`; 404 `RESOURCE_NOT_FOUND`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/parking/me/assignment`

My assignment: The caller's live assignment (student/guard/administrator)

Auth: bearer, roles `administrator`, `faculty`, `guard`, `staff`, `student`.

Example request:

```http
GET /api/v1/parking/me/assignment HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "assignment": {
      "assignment_id": "e086669a-8caa-4e26-946b-2962e43be992",
      "status": "held",
      "lot_code": "B2",
      "space_code": "B-P7277DEB2F4",
      "expires_at": "2026-11-27T23:46:21.530241+00:00"
    }
  },
  "error": null,
  "meta": {
    "request_id": "1051bdb4-5b0c-46b2-b97e-33fa71d39353",
    "timestamp": "2026-11-27T23:36:21.795065Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 422 `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## guard-cases

### `GET /api/v1/guard/cases`

List cases: Open review cases, filters + paging

Auth: bearer, roles `administrator`, `guard`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `kind` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 4}, {"type": "null"}]}` |
| `status` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |
| `min_age_seconds` | query | no | `{"anyOf": [{"type": "integer", "maximum": 31536000, "minimum": 0}, {"type": "nul` |
| `max_age_seconds` | query | no | `{"anyOf": [{"type": "integer", "maximum": 31536000, "minimum": 0}, {"type": "nul` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/guard/cases HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 73,
    "limit": 25,
    "offset": 0,
    "cases": [
      {
        "case_type": "slot",
        "case_id": "5bea13e8-7060-44b0-bb4a-39025c7b55e6",
        "kind": "held_slot",
        "reason": "HELD_SLOT_OCCUPIED",
        "status": "open",
        "lot_code": "B2",
        "raised_at": "2026-11-23T15:04:05+00:00",
        "age_seconds": 376347,
        "claimed": false,
        "claimed_by_you": false,
        "claim_expires_at": null
      },
      {
        "case_type": "slot",
        "case_id": "4ed1aa2c-f75a-463c-95e5-45a166438956",
        "kind": "held_slot",
        "reason": "HELD_SLOT_OCCUPIED",
        "status": "open",
        "lot_code": "B2",
        "raised_at": "2026-11-23T15:04:15+00:00",
        "age_seconds": 376337,
        "claimed": false,
        "claimed_by_you": false,
        "claim_expires_at": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "08d9b552-dd40-42d0-800a-d0e31f21077f",
    "timestamp": "2026-11-27T23:36:32.507117Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `KIND_FILTER`, `LOT_FILTER`.

### `GET /api/v1/guard/cases/{case_type}/{case_id}`

Read case: One case with its context

Auth: bearer, roles `administrator`, `guard`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `case_type` | path | yes | `{"enum": ["access", "slot"], "type": "string"}` |
| `case_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/guard/cases/{case_type}/{case_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "case_type": "access",
    "case_id": "9cb5759b-b285-4d4d-8aea-7990109981d7",
    "kind": "entry",
    "reason": "UNKNOWN_PLATE",
    "status": "claimed",
    "lot_code": null,
    "raised_at": "2026-11-27T23:30:16.199589+00:00",
    "age_seconds": 0,
    "claimed": true,
    "claimed_by_you": false,
    "claim_expires_at": "2026-11-27T23:40:16.284061+00:00",
    "claim_holder": "S-5868CD09A5BB42FDAD82",
    "attempt": {
      "id": "9cb5759b-b285-4d4d-8aea-7990109981d7",
      "gate_id": "P9G-5586e983b6",
      "lane_id": "lane-entry",
      "direction": "entry",
      "vehicle_type": "car",
      "state": "guard_review_required",
      "expires_at": "2026-11-27T23:40:16.196197+00:00"
    },
    "raised_by": {
      "event_id": "432d8737-e61a-49e5-bb91-03ccd9871fa6",
      "decided_at": "2026-11-27T23:30:16.199589+00:00",
      "reason_code": "UNKNOWN_PLATE",
      "source": "automated",
      "initiator_device": {
        "producer_id": "p9t-gate-1e31581042",
        "device_kind": "gate_controller"
      }
    },
    "current_decision": {
      "event_id": "432d8737-e61a-49e5-bb91-03ccd9871fa6",
      "outcome": "review",
      "reason_code": "UNKNOWN_PLATE"
    },
    "vehicle": null,
    "user_display_code": null,
    "visit": null,
    "reviews": []
  },
  "error": null,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/guard/cases/{case_type}/{case_id}/claim`

Claim: Claim (exactly one guard wins)

Auth: bearer, roles `guard`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `case_type` | path | yes | `{"enum": ["access", "slot"], "type": "string"}` |
| `case_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/guard/cases/{case_type}/{case_id}/claim HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "case_type": "access",
    "case_id": "b7e0a507-bb8c-47c0-9894-e9c16fc06fd3",
    "claim_id": "e10e6f20-1a80-4c58-8b9b-d708d674c72b",
    "claimed_at": "2026-11-27T23:30:15.001190+00:00",
    "claim_expires_at": "2026-11-27T23:40:15.001190+00:00"
  },
  "error": null,
  "meta": {
    "request_id": "7d3ac1d8-3089-40ad-9b0e-60a2756a0952",
    "timestamp": "2026-11-27T23:30:15.013631Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CASE_CLAIMED`, `CASE_EXPIRED`.

### `POST /api/v1/guard/cases/{case_type}/{case_id}/release`

Release: Release a claim

Auth: bearer, roles `guard`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `case_type` | path | yes | `{"enum": ["access", "slot"], "type": "string"}` |
| `case_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/guard/cases/{case_type}/{case_id}/release HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "case_type": "access",
    "case_id": "9cb5759b-b285-4d4d-8aea-7990109981d7",
    "released": true
  },
  "error": null,
  "meta": {
    "request_id": "8079ca9b-4434-4a27-9999-0948d6ffc26d",
    "timestamp": "2026-11-27T23:30:16.590987Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CASE_CLAIMED`.

### `POST /api/v1/guard/cases/{case_type}/{case_id}/resolve`

Resolve: Approve/deny with a reason (needs your claim)

Auth: bearer, roles `guard`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `case_type` | path | yes | `{"enum": ["access", "slot"], "type": "string"}` |
| `case_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `decision` | string | yes | one of `approve`, `deny` |
| `reason` | string | yes | minLength 10; maxLength 500 |
| `slot_action` | string or null | no | one of `reassign`, `release`, `keep` |

Example request:

```http
POST /api/v1/guard/cases/{case_type}/{case_id}/resolve HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "decision": "deny",
  "reason": "Synthetic guard checked the vehicle on camera"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "case_type": "access",
    "case_id": "dbac5c45-ec7e-4b13-a7d0-0ad8725afe7d",
    "decision": "deny",
    "review_id": "bb262fab-ec2d-41fa-baa8-2f540108157a",
    "decision_event_id": "da695587-144e-4438-ae8c-feb9efc8c924",
    "direction": "exit",
    "gate": "stays_closed"
  },
  "error": null,
  "meta": {
    "request_id": "c4626e3d-8d18-405c-a792-e37ccb2f7065",
    "timestamp": "2026-11-27T23:30:16.270757Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `CASE_ALREADY_RESOLVED`, `CLAIM_REQUIRED`, `SLOT_ACTION_INVALID`, `SLOT_ACTION_NOT_ALLOWED`.

### `GET /api/v1/guard/monitor/cameras`

Monitor cameras: Per-camera liveness

Auth: bearer, roles `administrator`, `guard`.

Example request:

```http
GET /api/v1/guard/monitor/cameras HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "offline_after_seconds": 60,
    "cameras": [
      {
        "producer_id": "occupancy-area-b1-01",
        "lot_code": "B1",
        "device_kind": "occupancy_camera",
        "active": true,
        "online": false,
        "last_seen_at": null,
        "seconds_since_seen": null,
        "last_heartbeat": null
      },
      {
        "producer_id": "occupancy-area-b2-01",
        "lot_code": "B2",
        "device_kind": "occupancy_camera",
        "active": true,
        "online": false,
        "last_seen_at": null,
        "seconds_since_seen": null,
        "last_heartbeat": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "6a2b8d15-e6d1-469f-82a6-760c27075b75",
    "timestamp": "2026-11-27T23:36:32.823082Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/guard/monitor/events`

Monitor events: Recent event feed

Auth: bearer, roles `administrator`, `guard`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 50}` |
| `event_type` | query | no | `{"anyOf": [{"type": "string", "maxLength": 40}, {"type": "null"}]}` |

Example request:

```http
GET /api/v1/guard/monitor/events HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "events": [
      {
        "event_id": "e09b3f6d-324e-433f-8eaa-163f0490d822",
        "event_type": "device_heartbeat",
        "producer_id": "p8t-occu-32a2dc7e55",
        "correlation_id": null,
        "occurred_at": "2026-11-27T23:37:19+00:00",
        "received_at": "2026-11-27T23:37:19+00:00",
        "summary": {
          "status": "online"
        }
      },
      {
        "event_id": "571ec122-07c9-4c0c-a062-119ae9bed479",
        "event_type": "access_decision",
        "producer_id": "phase6-decision-service",
        "correlation_id": "31aa1b3c-8fff-47d2-b758-404a695b8e7c",
        "occurred_at": "2026-11-27T23:36:32.384139+00:00",
        "received_at": "2026-11-27T23:36:32.390448+00:00",
        "summary": {
          "outcome": "review",
          "reason_code": "EXIT_NO_ACTIVE_VISIT",
          "source": "automated"
        }
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "751c6415-1eb7-4dba-b1f2-0c0e0b8bfcc4",
    "timestamp": "2026-11-27T23:36:32.883530Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/guard/monitor/lots`

Monitor lots: Per-lot occupancy summary (B5 = overflow)

Auth: bearer, roles `administrator`, `guard`.

Example request:

```http
GET /api/v1/guard/monitor/lots HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "lots": [
      {
        "lot_code": "B1",
        "name": "Lot B1",
        "kind": "sensed",
        "status": "open",
        "total": 0,
        "total_car": 0,
        "total_motorcycle": 0,
        "available_car": 0,
        "available_motorcycle": 0,
        "held": 0,
        "assigned": 0,
        "reserved": 0,
        "occupied": 0,
        "unknown": 0,
        "maintenance": 0,
        "available": 0,
        "overflow": false
      },
      {
        "lot_code": "B2",
        "name": "Lot B2",
        "kind": "sensed",
        "status": "open",
        "total": 0,
        "total_car": 0,
        "total_motorcycle": 0,
        "available_car": 0,
        "available_motorcycle": 0,
        "held": 0,
        "assigned": 0,
        "reserved": 0,
        "occupied": 0,
        "unknown": 0,
        "maintenance": 0,
        "available": 0,
        "overflow": false
      }
    ]
  },
  "error": null,
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.
