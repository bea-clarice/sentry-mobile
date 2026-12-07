# SENTRY API handoff: Plate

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

## For the plate (LPR) and gate team

* Devices authenticate with a device key: `Authorization: Bearer <device key>` (format `sdk1.<producer_id>.<secret>`).
  Keys are created by `backend\scripts\dev_db\seed_demo_dev.py` and shown once: get a new one with
  `.venv\Scripts\python.exe scripts\dev_db\seed_demo_dev.py --rotate-device-key demo-lpr-cam-01` (from `backend\`).
  Demo producers: entry lane `demo-lpr-cam-01` (plate), `demo-gate-01` (gate); exit lane `demo-exit-lpr-cam-01`,
  `demo-exit-gate-01`. Keep keys out of source code and logs.
* Flow per vehicle: the initiating device registers the attempt (`POST /api/v1/lanes/attempts`), each sensor sends its
  observation (`POST /api/v1/lanes/events`, `schema_version` "1.0" or "1.0.0" since contract 1.1.0 - the same
  schema; candidate schemas in `contracts/events/v1/`), the backend
  decides; after the barrier, the gate confirms with `POST /api/v1/access/passages`. A lane holds one open attempt
  at a time. Resending the same event is a replay (`meta.idempotent_replay: true`); different content under the same
  event id is `409`.
* A missing or wrong device key always answers `401` (contract 1.0.1: the key is checked before the body);
  `422` means the key was accepted and the body is invalid.
* Send `POST /api/v1/devices/heartbeats` every 60 s from every device.

## Routes (4)

* `POST /api/v1/devices/heartbeats` - Heartbeat: One device heartbeat per POST (any active registered device)
* `POST /api/v1/lanes/attempts` - Register attempt: Initiating device registers one working attempt
* `POST /api/v1/lanes/events` - Ingest event: A device submits one r4 schema 1.0 observation
* `POST /api/v1/access/passages` - Passage: Gate device (Phase 5 device credential)

## occupancy-devices

### `POST /api/v1/devices/heartbeats`

Heartbeat: One device heartbeat per POST (any active registered device)

Auth: device key.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `event_id` | string | yes | format uuid |
| `schema_version` | string | yes |  |
| `event_type` | string | yes |  |
| `occurred_at` | string | yes | pattern \d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{1,6})?(Z|\+00:00); format date-time |
| `producer_id` | string | yes | pattern ^[a-z0-9][a-z0-9_-]{2,63}$ |
| `correlation_id` | null | yes |  |
| `data` | object | yes |  |
| `data.boot_id` | string | yes | format uuid |
| `data.calibration_version` | string | no | pattern ^[A-Za-z0-9][A-Za-z0-9._:+/-]{0,99}$ |
| `data.firmware_version` | string | no | pattern ^[A-Za-z0-9][A-Za-z0-9._:+/-]{0,99}$ |
| `data.last_error_code` | string or null | no | pattern ^[A-Za-z0-9][A-Za-z0-9._:+/-]{0,99}$ |
| `data.model_version` | string | no | pattern ^[A-Za-z0-9][A-Za-z0-9._:+/-]{0,99}$ |
| `data.sequence_number` | integer | yes | minimum 1; maximum 9007199254740991 |
| `data.status` | string | no | one of `online`, `degraded`, `offline` |
| `data.uptime_seconds` | integer | no | minimum 0; maximum 9007199254740991 |

Example request:

```http
POST /api/v1/devices/heartbeats HTTP/1.1
Authorization: Bearer <device key>
Content-Type: application/json

{
  "event_id": "162780b0-a47b-4cdc-9b56-ca377c84a182",
  "schema_version": "1.0.0",
  "event_type": "device_heartbeat",
  "occurred_at": "2026-11-27T23:36:29Z",
  "producer_id": "p8t-occu-d03f7b6884",
  "correlation_id": null,
  "data": {
    "boot_id": "af0ceca3-1d06-4592-b09c-df410e0cdbde",
    "sequence_number": 1,
    "status": "online",
    "uptime_seconds": 60,
    "firmware_version": "p8t-fw-1"
  }
}
```

Example response (202):

```json
{
  "ok": true,
  "data": {
    "event_id": "162780b0-a47b-4cdc-9b56-ca377c84a182",
    "recorded": true
  },
  "error": null,
  "meta": {
    "request_id": "d82e981b-c100-49bf-962b-a8be8e262803",
    "timestamp": "2026-11-27T23:36:29.162171Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

Rule codes seen in `error.details[0].code`: `EVENT_ID_REUSED`, `STREAM_POSITION_REUSED`.


## device-ingest

### `POST /api/v1/lanes/attempts`

Register attempt: Initiating device registers one working attempt

Auth: device key.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `attempt_id` | string | yes | format uuid |
| `checkpoint_id` | string | yes | pattern ^[A-Za-z0-9_.:-]{1,80}$ |
| `lane_id` | string | yes | pattern ^[A-Za-z0-9_.:-]{1,80}$ |
| `direction` | string | yes | one of `entry`, `exit` |
| `vehicle_type` | string | no | one of `car`, `motorcycle` |
| `initiating_event` | object | yes |  |
| `initiating_event.source_id` | string | yes | pattern ^[A-Za-z0-9_.:-]{1,80}$ |
| `initiating_event.event_id` | string | yes | format uuid |

Example request:

```http
POST /api/v1/lanes/attempts HTTP/1.1
Authorization: Bearer <device key>
Content-Type: application/json

{
  "attempt_id": "5d9ebc18-e6c3-4879-9b6a-dd8f9808ce0f",
  "checkpoint_id": "P5G-aac6c29ae7",
  "lane_id": "lane-1",
  "direction": "entry",
  "vehicle_type": "car",
  "initiating_event": {
    "source_id": "p5-lpr-aac6c29ae7",
    "event_id": "19333de6-fb5d-4fff-ae25-632fab863b5f"
  }
}
```

Example response (202):

```json
{
  "ok": true,
  "data": {
    "attempt_id": "5d9ebc18-e6c3-4879-9b6a-dd8f9808ce0f",
    "canonical_access_attempt_id": "89ebe717-d367-4fca-bdd2-069eef36c540",
    "workflow_ref": "p5dev-car-entry",
    "required_modalities": [
      "face",
      "lpr"
    ],
    "expires_at": "2026-11-27T23:31:24.462745Z",
    "receipt_closes_at": "2026-11-27T23:29:27.462745Z"
  },
  "error": null,
  "meta": {
    "request_id": "4999f069-f2ca-40e4-a36e-cc0eb228984f",
    "timestamp": "2026-11-27T23:29:25.125805Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `SOURCE_NOT_AUTHORIZED`; 409 `ATTEMPT_NOT_OPEN`, `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.

### `POST /api/v1/lanes/events`

Ingest event: A device submits one r4 schema 1.0 observation

Auth: device key.

Example request:

```http
POST /api/v1/lanes/events HTTP/1.1
Authorization: Bearer <device key>
Content-Type: application/json

{
  "schema_version": "1.0",
  "kind": "lpr",
  "source_id": "p5-lpr-aac6c29ae7",
  "event_id": "19333de6-fb5d-4fff-ae25-632fab863b5f",
  "attempt_id": "5d9ebc18-e6c3-4879-9b6a-dd8f9808ce0f",
  "occurred_at": "2026-11-27T23:29:24.125805+00:00",
  "checkpoint_id": "P5G-aac6c29ae7",
  "lane_id": "lane-1",
  "direction": "entry",
  "plate": "AC4184EC",
  "confidence": 0.97
}
```

Example response (202):

```json
{
  "ok": true,
  "data": {
    "event_id": "19333de6-fb5d-4fff-ae25-632fab863b5f",
    "attempt_id": "5d9ebc18-e6c3-4879-9b6a-dd8f9808ce0f",
    "canonical_access_attempt_id": "89ebe717-d367-4fca-bdd2-069eef36c540",
    "state": "observation_received",
    "modality": "lpr",
    "correlation_status": "COLLECTING",
    "missing_modalities": [
      "face"
    ],
    "authorization": {
      "decision": null,
      "non_authorizing": true,
      "statement": "Phase 5 correlation outcome only. Not an access decision and not a gate command."
    }
  },
  "error": null,
  "meta": {
    "request_id": "c7bed53c-3760-43b2-bf99-8d8320df600a",
    "timestamp": "2026-11-27T23:29:25.418059Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `SOURCE_NOT_AUTHORIZED`; 409 `ATTEMPT_NOT_OPEN`, `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.


## access-decisions

### `POST /api/v1/access/passages`

Passage: Gate device (Phase 5 device credential)

Auth: device key.

Request body:

| Field | Type | Required | Rules |
|---|---|---|---|
| `decision_event_id` | string | yes | format uuid |
| `passage_reference` | string | yes | pattern ^[A-Za-z0-9_.:-]{1,100}$ |
| `outcome` | string | yes | one of `passed`, `timed_out` |
| `occurred_at` | string | yes | format date-time |

Example request:

```http
POST /api/v1/access/passages HTTP/1.1
Authorization: Bearer <device key>
Content-Type: application/json

{
  "decision_event_id": "2de1de82-c40c-4a0a-b535-bd2c83efe2ce",
  "passage_reference": "out-3bfa96ba3c",
  "outcome": "passed",
  "occurred_at": "2026-11-27T23:29:42.571406+00:00"
}
```

Example response (200):

```json
{
  "ok": true,
  "data": {
    "passage_id": "2e373947-b884-4bf1-9a7d-0f5e81c1219d",
    "passage_event_id": "c05fd5ad-a0bc-44bb-b82d-bb78129b1743",
    "decision_event_id": "2de1de82-c40c-4a0a-b535-bd2c83efe2ce",
    "canonical_access_attempt_id": "03e5d506-96ef-4f5a-89a4-76479260e258",
    "outcome": "passed"
  },
  "error": null,
  "meta": {
    "request_id": "15c38ab6-f556-4527-8f32-eb6de758ba54",
    "timestamp": "2026-11-27T23:29:42.612286Z",
    "contract_version": "1.1.0",
    "idempotent_replay": false
  }
}
```

Errors: 401 `AUTHENTICATION_REQUIRED`; 403 `ACCESS_DENIED`; 404 `RESOURCE_NOT_FOUND`; 409 `CONFLICT`; 422 `REQUEST_INVALID`, `VALIDATION_ERROR`; 503 `SERVICE_UNAVAILABLE`.
