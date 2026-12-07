# SENTRY API handoff: Flutter Mobile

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

## For the mobile app (students, faculty, staff, guests)

* Sign in: `POST /api/v1/auth/login {identifier, password}` - identifier is the University ID, the Guest ID, or the
  guest's registered e-mail. The answer holds `access_token` and `refresh_token`; send `Authorization: Bearer
  <access_token>`. Refresh with `POST /api/v1/auth/refresh`: the old refresh token is used up; never send it twice (a
  replay signs the session out). On `401` sign in again.
* First sign-in of an account an administrator created: the normal login answers `401`; then call
  `POST /api/v1/auth/first-login {university_id, password: <general password>}` -> `setup_ticket` (10 minutes) ->
  `POST /api/v1/auth/first-login/complete {setup_ticket, new_password, repeat_password}` -> sign in.
  Forgotten passwords are reset only by an administrator (there is no self-service reset). After a reset, a guest
  gives the registered e-mail (or the Guest ID) as `university_id` at first login (contract 1.0.1).
* Change password (every role, guests too): `POST /api/v1/auth/password/change {current_password, new_password}`;
  every session ends, so sign in again with the new password.
* Guests register themselves: `POST /api/v1/guest/register {full_name, email, password, phone?, organization?}`
  -> `guest_id`. Registration returns no tokens: right after it, call `POST /api/v1/auth/login` with the e-mail and
  password. A rejected visit shows its `decision_reason` on the visit itself (plain text; show it as text).
* `GET /api/v1/me` answers guests `403 ACCESS_DENIED` (`FORBIDDEN_ROLE`): guests use `/api/v1/guest/profile`.
* Live updates (optional; polling works without them): `POST /api/v1/me/live-ticket` -> `{ticket, protocol,
  path}` (one use, 30 s), then open the WebSocket `ws://127.0.0.1:8765/api/v1/ws/updates` with
  `Sec-WebSocket-Protocol: sentry.live.v1, ticket.<ticket>` (never put the ticket in the URL). Messages are signals
  only (`{"type":"event","topic":...}`): refetch the screen's data. Answer every `ping` with `{"type":"pong"}`.
  Topics: `lot_availability`, `assignment` (own), `visit_status` (guests, own).

## Routes (36)

* `POST /api/v1/auth/login` - Log in with a University ID (guests - e-mail) and password.
* `POST /api/v1/auth/refresh` - Rotate the refresh token and issue a new token pair.
* `POST /api/v1/auth/logout` - Revoke the current session only.
* `GET /api/v1/me` - Read the caller's own profile.
* `POST /api/v1/auth/password/change` - Change the authenticated caller's password.
* `POST /api/v1/auth/first-login` - First login (first login)
* `POST /api/v1/auth/first-login/complete` - First login complete (first login)
* `GET /api/v1/guest/parking-access` - Parking access: GUEST-02: {available, date} (approved visit today)
* `GET /api/v1/guest/profile` - Profile (guest)
* `POST /api/v1/guest/profile` - Update profile (guest)
* `POST /api/v1/guest/register` - Register (guest)
* `GET /api/v1/guest/vehicles` - Vehicles (guest)
* `POST /api/v1/guest/vehicles` - Add vehicle (guest)
* `POST /api/v1/guest/vehicles/{vehicle_id}/remove` - Remove vehicle (guest)
* `GET /api/v1/guest/visits` - My visits (guest)
* `POST /api/v1/guest/visits` - Create visit (guest)
* `GET /api/v1/guest/visits/{visit_id}` - My visit: With its history
* `POST /api/v1/guest/visits/{visit_id}/cancel` - Cancel visit (guest)
* `POST /api/v1/guest/visits/{visit_id}/edit` - Edit visit (guest)
* `GET /api/v1/guest/visits/{visit_id}/pass` - My pass: The entry code, only while approved
* `GET /api/v1/me/face` - Mine: Own status: enrolled | not_enrolled | withdrawn
* `GET /api/v1/me/history` - My history: Filters: from, to, vehicle_id, lot, result, direction, limit, offset
* `GET /api/v1/me/history/{attempt_id}` - My event (member)
* `POST /api/v1/me/live-ticket` - Live ticket: Bearer (every role) -> {ticket, expires_in, protocol, path}: one use, 30 s
* `GET /api/v1/me/parking/assignments` - My assignments: Past and current slot holds/assignments
* `GET /api/v1/me/rfid` - My rfid: My RFID credentials (UID masked) + my requests
* `POST /api/v1/me/rfid/link-request` - Request link (member)
* `POST /api/v1/me/rfid/{credential_id}/report` - Report (member)
* `GET /api/v1/me/vehicles` - My vehicles: My vehicles + status (pending/approved/rejected/deactivated)
* `POST /api/v1/me/vehicles` - Register vehicle: Register a car (plate) or a motorcycle (no plate: RULES-01,
* `POST /api/v1/me/vehicles/{vehicle_id}/removal-request` - Request removal: Ask an administrator to remove it
* `POST /api/v1/me/vehicles/{vehicle_id}/update` - Edit my vehicle: Edit while pending
* `GET /api/v1/parking/lots/availability` - Availability: Per-lot availability counts (student/guard/administrator)
* `GET /api/v1/parking/maps` - Maps: MAP-01: lots B1-B5 with map state and slot totals (as availability)
* `GET /api/v1/parking/maps/{lot_code}` - Lot map: MAP-01: one lot's layout + live slot status (as availability)
* `GET /api/v1/parking/me/assignment` - My assignment: The caller's live assignment (student/guard/administrator)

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


## guest

### `GET /api/v1/guest/parking-access`

Parking access: GUEST-02: {available, date} (approved visit today)

Auth: bearer, roles `guest`.

Example request:

```http
GET /api/v1/guest/parking-access HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "available": false,
    "date": "2026-11-28",
    "timezone": "Asia/Manila",
    "visit_id": null,
    "reason": "GUEST_PARKING_NOT_AVAILABLE"
  },
  "error": null,
  "meta": {
    "request_id": "54a05485-94a7-45a0-905e-5446213e43e6",
    "timestamp": "2026-11-27T23:34:13.434160Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/guest/profile`

Profile (guest)

Auth: bearer, roles `guest`.

Example request:

```http
GET /api/v1/guest/profile HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "guest_id": "GUEST-C5MN5WCX64",
    "full_name": "Synthetic Guest",
    "display_code": "G-F9067C1DC53F422899CA",
    "role": "guest",
    "email": "person11@example.invalid",
    "email_verified": false,
    "phone": "+63 900 000 0000",
    "organization": null
  },
  "error": null,
  "meta": {
    "request_id": "9cb83082-0084-4f1e-9b78-deed5cce5d82",
    "timestamp": "2026-11-27T23:32:58.776957Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/guest/profile`

Update profile (guest)

Auth: bearer, roles `guest`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `full_name` | string or null | no | maxLength 600 |
| `phone` | string or null | no | maxLength 600 |
| `organization` | string or null | no | maxLength 600 |

Example request:

```http
POST /api/v1/guest/profile HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "organization": "ACME"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "guest_id": "GUEST-KZ3XDTXW9U",
    "full_name": "Ana Guest",
    "display_code": "G-D67227DCFAEE4C5F8274",
    "role": "guest",
    "email": "person18@example.invalid",
    "email_verified": false,
    "phone": "+63 900 000 0000",
    "organization": "ACME"
  },
  "error": null,
  "meta": {
    "request_id": "c5d117cf-7e77-4ef3-8591-77acb0df7778",
    "timestamp": "2026-11-27T23:33:00.910816Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `NAME_LOCKED_BY_APPROVED_VISIT`.

### `POST /api/v1/guest/register`

Register (guest)

Auth: public.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `full_name` | string | yes | maxLength 600 |
| `email` | string | yes | maxLength 600 |
| `password` | string or null | no | format password |
| `phone` | string or null | no | maxLength 600 |
| `organization` | string or null | no | maxLength 600 |

Example request:

```http
POST /api/v1/guest/register HTTP/1.1
Content-Type: application/json

{
  "full_name": "Direct Guest",
  "email": "person19@example.invalid",
  "password": "example passphrase only"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "accepted": true,
    "guest_id": "GUEST-4X9CMYFWSR",
    "email_verified": false
  },
  "error": null,
  "meta": {
    "request_id": "659e125b-3e18-4062-94b2-81f9e0ac36e7",
    "timestamp": "2026-11-27T23:30:08.636555Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 429 `RATE_LIMITED`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `EMAIL_INVALID`, `EMAIL_IN_USE`, `FULL_NAME_INVALID`, `PASSWORD_REJECTED`, `PHONE_INVALID`.

### `GET /api/v1/guest/vehicles`

Vehicles (guest)

Auth: bearer, roles `guest`.

Example request:

```http
GET /api/v1/guest/vehicles HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicles": []
  },
  "error": null,
  "meta": {
    "request_id": "07ac912e-7abf-4a3c-b4b8-c84fe3326cfd",
    "timestamp": "2026-11-27T23:33:04.230933Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/guest/vehicles`

Add vehicle (guest)

Auth: bearer, roles `guest`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `vehicle_type` | string | yes | one of `car`, `motorcycle` |
| `plate` | string | yes | maxLength 600 |
| `details` | string or null | no | maxLength 600 |

Example request:

```http
POST /api/v1/guest/vehicles HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "vehicle_type": "car",
  "plate": "GS689FFF",
  "details": "white sedan"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicles": [
      {
        "vehicle_id": "7bc333e9-4fd5-4acd-807d-4d7df749e535",
        "vehicle_type": "car",
        "plate": "GS689FFF",
        "details": "white sedan"
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "a2d33b1e-4d26-41e1-8444-3a4985fa5c3c",
    "timestamp": "2026-11-27T23:33:04.331913Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/guest/vehicles/{vehicle_id}/remove`

Remove vehicle (guest)

Auth: bearer, roles `guest`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/guest/vehicles/{vehicle_id}/remove HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicles": []
  },
  "error": null,
  "meta": {
    "request_id": "b1da8fba-568d-4f96-85da-ba5b8dda45d3",
    "timestamp": "2026-11-27T23:33:08.787805Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/guest/visits`

My visits (guest)

Auth: bearer, roles `guest`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/guest/visits HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 0,
    "limit": 25,
    "offset": 0,
    "visits": []
  },
  "error": null,
  "meta": {
    "request_id": "3b2458a6-fade-4aee-ac27-141605e54398",
    "timestamp": "2026-11-27T23:33:04.514762Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/guest/visits`

Create visit (guest)

Auth: bearer, roles `guest`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `visit_date` | string | yes | format date |
| `arrival_at` | string | yes | format date-time |
| `departure_at` | string | yes | format date-time |
| `purpose` | string | yes | maxLength 600 |
| `host` | string | yes | maxLength 600 |
| `with_vehicle` | boolean | yes |  |
| `vehicle` | object or null | no |  |
| `vehicle_id` | string or null | no | format uuid |
| `request_id` | string | yes | format uuid |

Example request:

```http
POST /api/v1/guest/visits HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "request_id": "be3e60bd-96ad-48fc-acba-3b6dff238997",
  "visit_date": "2026-11-28",
  "arrival_at": "2026-11-27T23:37:55.299958+00:00",
  "departure_at": "2026-11-28T02:37:55.299958+00:00",
  "purpose": "Synthetic meeting",
  "host": "Registrar",
  "with_vehicle": false,
  "vehicle": null
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "c47fe210-455e-477a-b0d0-b94ef87ed553",
    "status": "pending",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:37:55.299958+00:00",
    "departure_at": "2026-11-28T02:37:55.299958+00:00",
    "valid_from": "2026-11-27T23:07:55.299958+00:00",
    "valid_until": "2026-11-28T03:07:55.299958+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": null,
    "decision_reason": null,
    "decided_at": null,
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:32:55.310310+00:00",
    "version": 1
  },
  "error": null,
  "meta": {
    "request_id": "1255951b-4e78-4a8f-a3bc-c0faf51efa67",
    "timestamp": "2026-11-27T23:32:55.341249Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `VEHICLE_NOT_FOUND`, `VISIT_DATE_MISMATCH`, `VISIT_LIMIT_REACHED`, `VISIT_ONE_DAY_ONLY`, `VISIT_TIME_INVALID`, `VISIT_TOO_FAR_AHEAD`.

### `GET /api/v1/guest/visits/{visit_id}`

My visit: With its history

Auth: bearer, roles `guest`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/guest/visits/{visit_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "163f4abb-dfc5-4f91-a18c-4009658d9556",
    "status": "cancelled",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:08.069379+00:00",
    "departure_at": "2026-11-28T02:38:08.069379+00:00",
    "valid_from": "2026-11-27T23:08:08.069379+00:00",
    "valid_until": "2026-11-28T03:08:08.069379+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "motorcycle",
      "plate": "GSA1D4ED",
      "details": null
    },
    "decision_reason": "Cancelled by the guest",
    "decided_at": "2026-11-27T23:33:08.164785+00:00",
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:33:07.992145+00:00",
    "version": 4,
    "history": [
      {
        "at": "2026-11-27T23:33:07.992145+00:00",
        "action": "created",
        "from": null,
        "to": "pending",
        "reason": null
      },
      {
        "at": "2026-11-27T23:33:08.082668+00:00",
        "action": "edited",
        "from": "pending",
        "to": "pending",
        "reason": null
      }
    ]
  },
  "error": null,
  "meta": {
    "request_id": "b76ef87b-c32b-465d-bfdc-a858da37db6e",
  ... (shortened)
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/guest/visits/{visit_id}/cancel`

Cancel visit (guest)

Auth: bearer, roles `guest`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/guest/visits/{visit_id}/cancel HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "163f4abb-dfc5-4f91-a18c-4009658d9556",
    "status": "cancelled",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:08.069379+00:00",
    "departure_at": "2026-11-28T02:38:08.069379+00:00",
    "valid_from": "2026-11-27T23:08:08.069379+00:00",
    "valid_until": "2026-11-28T03:08:08.069379+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "motorcycle",
      "plate": "GSA1D4ED",
      "details": null
    },
    "decision_reason": "Cancelled by the guest",
    "decided_at": "2026-11-27T23:33:08.164785+00:00",
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:33:07.992145+00:00",
    "version": 4
  },
  "error": null,
  "meta": {
    "request_id": "682dc403-f915-42eb-871f-4c57c750ba7e",
    "timestamp": "2026-11-27T23:33:08.228673Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `VISIT_ALREADY_ENTERED`.

### `POST /api/v1/guest/visits/{visit_id}/edit`

Edit visit (guest)

Auth: bearer, roles `guest`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `visit_date` | string | yes | format date |
| `arrival_at` | string | yes | format date-time |
| `departure_at` | string | yes | format date-time |
| `purpose` | string | yes | maxLength 600 |
| `host` | string | yes | maxLength 600 |
| `with_vehicle` | boolean | yes |  |
| `vehicle` | object or null | no |  |
| `vehicle_id` | string or null | no | format uuid |

Example request:

```http
POST /api/v1/guest/visits/{visit_id}/edit HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "visit_date": "2026-11-28",
  "arrival_at": "2026-11-27T23:38:08.069379+00:00",
  "departure_at": "2026-11-28T02:38:08.069379+00:00",
  "purpose": "Synthetic meeting",
  "host": "Registrar",
  "with_vehicle": true,
  "vehicle": {
    "vehicle_type": "motorcycle",
    "plate": "GSA1D4ED"
  }
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "visit_id": "163f4abb-dfc5-4f91-a18c-4009658d9556",
    "status": "pending",
    "gate_state": "not_entered",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:08.069379+00:00",
    "departure_at": "2026-11-28T02:38:08.069379+00:00",
    "valid_from": "2026-11-27T23:08:08.069379+00:00",
    "valid_until": "2026-11-28T03:08:08.069379+00:00",
    "purpose": "Synthetic meeting",
    "host": "Registrar",
    "vehicle": {
      "vehicle_type": "motorcycle",
      "plate": "GSA1D4ED",
      "details": null
    },
    "decision_reason": null,
    "decided_at": null,
    "entered_at": null,
    "left_at": null,
    "closed_by": null,
    "created_at": "2026-11-27T23:33:07.992145+00:00",
    "version": 2
  },
  "error": null,
  "meta": {
    "request_id": "9b15add7-eafe-4784-9958-7345c44640d1",
    "timestamp": "2026-11-27T23:33:08.086679Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `VISIT_NOT_PENDING`.

### `GET /api/v1/guest/visits/{visit_id}/pass`

My pass: The entry code, only while approved

Auth: bearer, roles `guest`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `visit_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/guest/visits/{visit_id}/pass HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "code": "BSUAL-0000",
    "qr_payload": "BSUAL-0000",
    "code_format": "v2",
    "guest_name": "Masked Guest 7dc107",
    "visit_date": "2026-11-28",
    "arrival_at": "2026-11-27T23:38:07.427423+00:00",
    "departure_at": "2026-11-28T02:38:07.427423+00:00",
    "valid_from": "2026-11-27T23:08:07.427423+00:00",
    "valid_until": "2026-11-28T03:08:07.427423+00:00",
    "vehicle": {
      "vehicle_type": "car",
      "plate": "GS6FB1EE",
      "details": "white sedan"
    },
    "status": "approved",
    "gate_state": "not_entered"
  },
  "error": null,
  "meta": {
    "request_id": "ed9dee8b-de5c-4112-bf04-cea6ab3d2f8d",
    "timestamp": "2026-11-27T23:33:07.503437Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `PASS_NOT_AVAILABLE`.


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

### `GET /api/v1/me/history`

My history: Filters: from, to, vehicle_id, lot, result, direction, limit, offset

Auth: bearer, roles `faculty`, `staff`, `student`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `from` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `to` | query | no | `{"anyOf": [{"type": "string", "format": "date-time"}, {"type": "null"}]}` |
| `vehicle_id` | query | no | `{"anyOf": [{"type": "string", "format": "uuid"}, {"type": "null"}]}` |
| `lot` | query | no | `{"anyOf": [{"type": "string", "maxLength": 4}, {"type": "null"}]}` |
| `result` | query | no | `{"anyOf": [{"type": "string", "maxLength": 60}, {"type": "null"}]}` |
| `direction` | query | no | `{"anyOf": [{"enum": ["entry", "exit"], "type": "string"}, {"type": "null"}]}` |
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/me/history HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 0,
    "limit": 25,
    "offset": 0,
    "events": []
  },
  "error": null,
  "meta": {
    "request_id": "52862695-6933-45dc-853b-a56e75cdd100",
    "timestamp": "2026-11-27T23:34:19.196558Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `RESULT_FILTER`.

### `GET /api/v1/me/history/{attempt_id}`

My event (member)

Auth: bearer, roles `faculty`, `staff`, `student`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `attempt_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
GET /api/v1/me/history/{attempt_id} HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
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
    "assignment_status": null
  },
  "error": null,
  "meta": {
    "request_id": "1161d34d-eafb-4d4a-b040-327aedc0a083",
    "timestamp": "2026-11-27T23:34:25.597633Z",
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

### `GET /api/v1/me/parking/assignments`

My assignments: Past and current slot holds/assignments

Auth: bearer, roles `faculty`, `staff`, `student`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `limit` | query | no | `{"type": "integer", "maximum": 100, "minimum": 1, "default": 25}` |
| `offset` | query | no | `{"type": "integer", "maximum": 10000, "minimum": 0, "default": 0}` |

Example request:

```http
GET /api/v1/me/parking/assignments HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "total": 0,
    "limit": 25,
    "offset": 0,
    "assignments": []
  },
  "error": null,
  "meta": {
    "request_id": "395f9572-1b9a-4539-984b-49ead81b0468",
    "timestamp": "2026-11-27T23:34:19.215592Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/me/rfid`

My rfid: My RFID credentials (UID masked) + my requests

Auth: bearer, roles `faculty`, `staff`, `student`.

Example request:

```http
GET /api/v1/me/rfid HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "credentials": [],
    "requests": []
  },
  "error": null,
  "meta": {
    "request_id": "288eaa7e-3488-4974-8068-80c3f5372fb2",
    "timestamp": "2026-11-27T23:29:22.061221Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/me/rfid/link-request`

Request link (member)

Auth: bearer, roles `faculty`, `staff`, `student`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `vehicle_id` | string | yes | format uuid |
| `note` | string or null | no | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/me/rfid/link-request HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "vehicle_id": "a5284ab5-519a-46dd-908b-0a82105ebb9f",
  "note": "Please issue a sticker tag"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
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
  "error": null,
  "meta": {
    "request_id": "9766f01e-7dca-4015-ace5-46c188d5bac1",
    "timestamp": "2026-11-27T23:29:38.226494Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `RFID_VEHICLE_ALREADY_LINKED`, `RFID_VEHICLE_NOT_MOTORCYCLE`.

### `POST /api/v1/me/rfid/{credential_id}/report`

Report (member)

Auth: bearer, roles `faculty`, `staff`, `student`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `credential_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `kind` | string | yes | one of `lost`, `damaged` |
| `note` | string or null | no | minLength 1; maxLength 500 |

Example request:

```http
POST /api/v1/me/rfid/{credential_id}/report HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "kind": "lost"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "request": {
      "request_id": "bdc76112-5be6-498b-8593-cdde8fe91289",
      "kind": "lost",
      "status": "open",
      "user_id": "6981e6a5-e596-46d8-bf29-8b5fdde03808",
      "university_id": "p4stu-4b7e9220-7aca14",
      "rfid_credential_id": "3edcc111-c645-4396-a58b-1e9cfd13b5ab",
      "vehicle_id": null,
      "note": null,
      "created_at": "2026-11-27T23:29:47.744371+00:00",
      "resolved_at": null,
      "resolution": null
    },
    "credential": {
      "credential_id": "3edcc111-c645-4396-a58b-1e9cfd13b5ab",
      "status": "inactive",
      "counts_at_gate": false,
      "rfid_uid": "????D2AA",
      "vehicle_id": "69a926c8-2fdb-45bf-a944-b5ff265547c1",
      "vehicle_plate": null,
      "loss_kind": null,
      "replaced_by_id": null,
      "replaces_id": null,
      "created_at": "2026-11-27T23:29:47.683283+00:00",
      "revoked_at": null
    }
  },
  "error": null,
  "meta": {
    "request_id": "c8b2c7dd-768a-4ff1-9d91-c43622054a70",
    "timestamp": "2026-11-27T23:29:47.754515Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `GET /api/v1/me/vehicles`

My vehicles: My vehicles + status (pending/approved/rejected/deactivated)

Auth: bearer, roles `faculty`, `staff`, `student`.

Example request:

```http
GET /api/v1/me/vehicles HTTP/1.1
Authorization: Bearer <access token>
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "vehicles": []
  },
  "error": null,
  "meta": {
    "request_id": "f1c3aa23-e5e3-48c5-bd36-b730db91535d",
    "timestamp": "2026-11-27T23:29:21.927515Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/me/vehicles`

Register vehicle: Register a car (plate) or a motorcycle (no plate: RULES-01,

Auth: bearer, roles `faculty`, `staff`, `student`.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `vehicle_type` | string | yes | one of `car`, `motorcycle` |
| `plate` | string or null | no | minLength 1; maxLength 30 |
| `make` | string or null | no | maxLength 60 |
| `model` | string or null | no | maxLength 60 |
| `color` | string or null | no | maxLength 30 |
| `document` | object or null | no |  |

Example request:

```http
POST /api/v1/me/vehicles HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "vehicle_type": "car",
  "plate": "ACB40230"
}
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
    "rfid_status": null
  },
  "error": null,
  "meta": {
    "request_id": "ffc1c7b5-7466-4a2d-995c-86dcb95c6e39",
    "timestamp": "2026-11-27T23:29:22.171190Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `DOCUMENT_INVALID`, `PLATE_ALREADY_REGISTERED`, `PLATE_INVALID`, `PLATE_NOT_USED_FOR_MOTORCYCLE`.

### `POST /api/v1/me/vehicles/{vehicle_id}/removal-request`

Request removal: Ask an administrator to remove it

Auth: bearer, roles `faculty`, `staff`, `student`.

| Parameter | In | Required | Schema |
|---|---|---|---|
| `vehicle_id` | path | yes | `{"type": "string", "format": "uuid"}` |

Example request:

```http
POST /api/v1/me/vehicles/{vehicle_id}/removal-request HTTP/1.1
Authorization: Bearer <access token>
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
    "removal_requested_at": "2026-11-27T23:29:23.295948+00:00",
    "registered_at": "2026-11-27T23:29:22.954118+00:00",
    "rfid_credential_id": null,
    "rfid_status": null
  },
  "error": null,
  "meta": {
    "request_id": "dfea8cc2-422a-4c22-ba62-5a375588c4ce",
    "timestamp": "2026-11-27T23:29:23.302821Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/me/vehicles/{vehicle_id}/update`

Edit my vehicle: Edit while pending

Auth: bearer, roles `faculty`, `staff`, `student`.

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
| `document` | object or null | no |  |

Example request:

```http
POST /api/v1/me/vehicles/{vehicle_id}/update HTTP/1.1
Authorization: Bearer <access token>
Content-Type: application/json

{
  "color": "Black"
}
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
    "status": "pending",
    "counts_at_gate": false,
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
    "decided_at": null,
    "removal_requested_at": null,
    "registered_at": "2026-11-27T23:29:22.954118+00:00",
    "rfid_credential_id": null,
    "rfid_status": null
  },
  "error": null,
  "meta": {
    "request_id": "38357ea8-0a56-4230-a3bb-e4c0c9c86e97",
    "timestamp": "2026-11-27T23:29:23.178808Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `PLATE_NOT_USED_FOR_MOTORCYCLE`, `PLATE_REQUIRED_FOR_CAR`, `VEHICLE_NOT_PENDING`.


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
