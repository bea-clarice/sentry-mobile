# Developer Rules and System Integration Guide

AI-Powered Campus Parking and Access Management System

Document version: 1.1.0 | Updated: 2026-10-30 | SENTRY | Accountable owner: Integration Lead

## 1. Authority, scope, and approval status

This is the SENTRY programming rulebook for approximately 40 student developers sharing the existing `SMART PARKING SYSTEM BSU` workspace. `AI_Campus_Parking_System` is a historical logical label; no rename or nested repository is required. The [Master Project Structure](MASTER_PROJECT_STRUCTURE.md) owns directory placement and ownership. All paths here are relative to the current root.

**MUST / MUST NOT** are acceptance requirements. **SHOULD** requires a documented exception approved by the affected owner. A failed MUST blocks the affected PR or integration release. Each team appoints a lead and backup; the project appoints an integration lead, contract steward, QA coordinator, DevOps coordinator, and privacy custodian.

**Final QA evidence status:** this is the documentation package; the sibling `AI_Campus_Parking_System/` implementation is accessible and was inspected read-only. Router inclusion, six gated participant operations, two unprotected monitoring routes, Pydantic DTOs, ORM relationships/partial indexes, proposed contract files and the participant-import integration report are verified. Consumer modules are blocking scaffolds. No backend process/database/private input/device or Phase 4 operation was run. Neither tree exposes Git metadata; QA source hashes identify the evidence.

**Current interface status: PENDING APPROVAL / UNVERIFIED.** Sections 5–7 retain one PROVISIONAL candidate, indexed and completed by [CANDIDATE-2026-10-30.2](../DEVELOPER_HANDOFF/02_INTEGRATION_CONTRACTS.md). Its proposed wire literal `1.0.0` is not an approved release. The [status register](../DEVELOPER_HANDOFF/06_API_STATUS_AND_BLOCKERS.md) distinguishes source-verified monitoring, gated participant operations, proposed contracts, unimplemented handlers and unsupplied deployment sources. The [central register](../DEVELOPER_HANDOFF/02_INTEGRATION_CONTRACTS.md) now documents exact source-verified participant and health methods/DTOs/gates. Participant metadata uses contract_version `pending`, errors AUTHENTICATION_REQUIRED/ACCESS_DENIED and code-only registration DTOs, not this candidate's UUID-bearing business projections. All 28 proposed business/WS handlers remain absent; OpenAPI is comments only and schemas are pending approval.

SEC-01/SEC-02 remain unapproved for this handoff. Use synthetic inputs and mock authentication. No participant import/activation, private API access, biometric enrollment/training, guest activation, live device actuation or Phase 4 recovery/security approval is created here. The sibling `docs/operations/PARTICIPANT_IMPORT_INTEGRATION.md` was inspected as technical evidence; its protected input was not read/exported. SEC-01 is runtime DB least privilege and SEC-02 is SQL-function/search-path hardening, both OPEN; application authentication/privacy is a separate unimplemented bridge. Backend/database guides, code, existing contracts and operations implementations remain owner-controlled and unchanged.

Required approval process:

1. First obtain the owner's sanitized implementation/approval evidence and inspect existing machine-readable contracts. The contract steward opens a coordinated candidate review; reuse existing approved specifications if present. Only the authorized owner/steward adds or changes `contracts/openapi/openapi.yaml`, `contracts/events/v1/` and synthetic examples through that process, outside this documentation task.
2. Backend/database lead and every affected producer/consumer lead review routes, types, roles, errors, correlation, states, retries, and examples. Record names, date, commit, and schema version in `contracts/README.md`.
3. Validate OpenAPI, resolve schema references, validate examples with UUID/date-time format assertions enabled, and run provider/consumer contract tests. Pending text in this document is input to that PR.
4. Merge through protected `main`; record contract version `1.0.0` only after approval. Generate application clients/models from that commit or check manually written serializers against it.
5. If approval changes this proposal, update this guide, fixtures, mocks, and affected module guides in the same change. Runtime code must never depend on an unrecorded verbal agreement.

Approved machine-readable contracts govern wire formats. This guide governs system invariants. The companion blueprint governs paths. Module guides govern local implementation. Conflicts require a reviewed ADR and coordinated update before integration continues in the affected area.

## 2. System overview and integration boundary

| Component | Responsibility | Official communication |
|---|---|---|
| AI plate recognition | Car plate observations on entry and exit | Authenticated observations to FastAPI |
| AI face recognition | Person identity observations on entry | Authenticated observations to FastAPI |
| AI parking occupancy | Physical space occupancy observations | Authenticated observations to FastAPI |
| FastAPI backend | Authentication, identity agreement, authorization, visits, allocation, reviews, realtime projections | Approved HTTP/WS contracts |
| PostgreSQL | Authoritative system records, constraints, transactions | Backend/database layer only |
| Flutter Android mobile | Authenticated student profile, parking, history | FastAPI HTTP/WS only |
| Flutter Windows desktop | Guard/admin monitoring, reviews, devices, parking | FastAPI HTTP/WS only |
| ESP32 RFID / optional controller | RFID observations, heartbeat, controlled gate simulation | Wi-Fi to authenticated FastAPI endpoints |

```mermaid
flowchart LR
  Plate[Plate AI] --> API[FastAPI authority]
  Face[Face AI] --> API
  Occupancy[Occupancy AI] --> API
  ESP[ESP32 RFID / passage sensor] --> API
  Mobile[Flutter Android] <--> API
  Desktop[Flutter Windows] <--> API
  API <--> DB[(PostgreSQL)]
  API --> Gate[Optional gate controller]
  Passage[Independent trusted passage source] -->|separate passage evidence| API
```

The confirmed prototype configuration is **7 unique registered student participants, 8 registered vehicles, 5 cars and 3 motorcycles**. Codes are U001–U007 and V001–V008. U001/V001 car; U002/V002 motorcycle; U003/V003 car; U004/V004 motorcycle; U005/V005 car; U006/V006 motorcycle; U007/V007 car and U007/V008 car. Registration does not prove import/activation/consent/enrollment. U007's cars resolve to the same account while preserving separate vehicle records, observations and visits. Many-to-many authorization remains mandatory. [Synthetic mapping](../DEVELOPER_HANDOFF/01_SYSTEM_OVERVIEW.md) supplies no participant-building assignment. Lots remain A–D and existing building priorities are unchanged and backend-owned.

The required root paths are `docs/`, `contracts/{openapi,events,examples}/`, `backend/`, `database/`, `ai_services/{plate_recognition,face_recognition,parking_occupancy}/`, `apps/mobile/flutter_project/`, `apps/desktop/flutter_project/`, `hardware/esp32_rfid/`, `integration/{scenarios,tests}/`, `deployment/`, `scripts/`, and `.github/workflows/`. Use the blueprint's detailed tree rather than creating alternate spellings or nesting another Flutter project.

## 3. The 25 mandatory development rules

### Rule 1 — One source of truth

PostgreSQL is authoritative. Only the FastAPI backend/database layer, including reviewed migrations, seeds, and enrollment imports, may modify official records. Flutter, AI services, ESP32, and test clients MUST NOT receive database credentials or open database connections. AI caches and Flutter offline displays are disposable projections, never independent user/vehicle/authorization authorities. Database access is private to backend and operations identities; SQL is not exposed over an HTTP endpoint. Integration assertions may use a restricted read-only test identity; fixture setup uses backend-owned seed tooling against an isolated test database.

### Rule 2 — API-first integration

Use one approved OpenAPI document and versioned JSON Schema definitions. Specify every field's exact spelling, type, nullability, requiredness, allowed values, bounds, roles, response status, and error code. Disallow unknown input fields. Generated FastAPI OpenAPI must be checked against the reviewed contract, not silently overwrite it. A field rename, newly required field, enum expansion that breaks exhaustive consumers, semantic change, or error-code change requires a contract PR and consumer tests. No team independently adds `studentId`, `uid`, or `allow` when the approved field is `user_id`, `rfid_uid`, or `outcome`.

### Rule 3 — Separate recognition and authorization

AI services report observations and uncertainty. Backend resolves candidates against active official records and makes decisions. Plate recognition alone never authorizes a car; face recognition alone never authorizes a person; RFID alone never authorizes motorcycle entry; occupancy never reserves spaces. Recognition confidence is evidence, not permission. AI services never generate official `access_decision` or `parking_assignment` events. Gate controllers accept only current backend decisions scoped to their lane/direction.

### Rule 4 — Stable identifiers and safe correlation

Use canonical lowercase UUID strings for users, vehicles, events, access attempts, visits, assignments, reviews, spaces, and templates. Use stable, registered, nonsecret strings for device, gate, and lane IDs. Device IDs survive firmware restarts; credentials are separately rotated. UUIDv4 is the baseline proposal; collision handling still relies on database uniqueness. `U001` and `V001` are display codes with a UUID mapping, never UUID primary keys.

Backend creates a UUID `correlation_id` for one access attempt before receiving its recognition events. Bind it immutably to gate, lane, direction, vehicle type, initiating authenticated principal, registered capture devices, creation time, and deadline. `correlation_id` is the access-attempt identifier; do not add a second competing session ID. Producers obtain it through the session/bootstrap interface in section 5.

Never pair observations by nearest timestamp, latest face, plate text, or RFID UID alone. At a physical lane, allow only one active capture attempt until it finishes/clears; different lanes use different attempts. Backend dispatches the correlation ID and triggering plate/RFID event ID to the assigned face device. Face results must reference that exact trigger. Validate producer registration and gate/lane/direction on every event. Reject a result from another lane or expired attempt. Multiple people/faces or an uncertain physical subject require review/new capture; shared timing is insufficient. A new person, vehicle, direction, or abandoned attempt requires a new correlation UUID. Tests MUST interleave two attempts to prove isolation.

### Rule 5 — Shared timestamps

Use timezone-aware ISO 8601/RFC 3339 UTC strings ending in `Z`, e.g. `2026-10-23T02:15:30.123Z`. PostgreSQL timestamps use `timestamptz`; backend and DB sessions use UTC. Transmit `occurred_at` from the producer, persist trusted server `received_at` independently, and use server time for deadlines. Proposed clock-skew allowance is 5 seconds; untrusted/unsynchronized devices are degraded and cannot initiate authorization until synchronized. Preserve delayed observations for audit where policy permits, but never revive expired permission. Flutter displays Asia/Manila using a timezone-aware conversion; do not change stored values or compare formatted local strings. Example: `02:15Z` displays as `10:15` in Manila that day.

### Rule 6 — Standardized API responses

For the provisional business candidate use the envelopes, status codes, reason codes and examples in section 6. Actual health/participant response and validation DTOs were source-verified and must be preserved as documented in the central register; their Meta contract_version is pending and their auth codes differ from this proposal. Common sanitized exception handling exists in the backend foundation. Authentication failure, forbidden API use, business denial and infrastructure failure remain separate outcomes. Clients branch on codes, never English messages. Responses contain a request UUID and aware UTC server time; internal stack traces do not leave the backend.

### Rule 7 — Common event states

Keep observation receipt, identity verification, decision, physical passage, visit lifecycle, and assignment lifecycle separate. An HTTP `202` or an allowed decision is not an entry. Section 4 defines legal transitions and the transaction boundary. A camera seeing a vehicle in a parking space does not prove that vehicle passed the gate or identify its visit. UI must label pending/review/allowed/inside states accurately.

### Rule 8 — Database ownership

The backend/database team owns SQLAlchemy models, Alembic migrations, constraints, indexes, transactions, seed scripts, and integrity. Canonical models live in `backend/app/models/`; the single Alembic history lives in `backend/alembic/`. `database/` holds dictionary/ERD, seed inputs, diagnostics, and backup/restore tooling. This preserves the backend guide's layout without duplicate migration ownership.

The list of 19 entities in the blueprint is a **historical proposal**, not a verified implemented table count or instruction to rewrite the owner's database. Inspect current models/migrations before any separately authorized schema work. Add session/idempotency/outbox persistence only through reviewed migrations. Enforce unique normalized plate, credential identifier, active user–vehicle authorization pair, `(building_id, rank)`, `(building_id, parking_zone_id)`, and stable device ID. Enforce one active visit per vehicle and one live assignment per space, vehicle, and attempt using appropriate partial unique indexes and transaction checks. Do not impose a unique `user_id` on `vehicle_authorizations`; that would break many-to-many. Preserve the actual backend's pending-entry and active-visit rules. Inspected source indexes `uq_access_visits_active_user` and `uq_access_visits_active_vehicle` prohibit two active registered visits per user/vehicle; live assignment indexes also cover user, vehicle, space and attempt. U007 must close V007 before V008 entry. These are source persistence constraints, not working business APIs or authentication-session limits.

Foreign keys, enum/check constraints, version columns, event uniqueness, and transaction isolation must enforce invariants even under concurrent API workers. Requests for another team's schema change include purpose, fields, relationships, migration/backfill, privacy effects, and compatibility tests; other teams must not create parallel schemas.

### Rule 9 — Configuration management

Never hardcode passwords, secrets, biometric data, tokens, private developer-specific network addresses, or production credentials. Track `.env.example` with empty secrets and comments; ignore real `.env`/overrides. Backend uses documented environment variables and fails startup when mandatory settings are missing. AI services receive only scoped API credentials and their own paths/settings. Flutter build configuration holds public URLs/settings only; runtime login tokens use platform secure storage. Do not put tokens in URLs, screenshots, CI artifacts, or `--dart-define` files. Section 10 defines environment profiles and example variable names.

### Rule 10 — Dependency management

Each module delivers a manifest, exact tested resolution/lock, supported OS/hardware, and clean-install instructions. Baseline versions in section 10 are proposed project support targets, not assertions of the newest available releases. Use a separate Python environment per AI service and backend; GPU extras are optional and separately documented. No all-AI installation is required for a Flutter developer or unrelated AI team. Flutter apps each commit `pubspec.lock`. Firmware records exact core/board/library/tool versions. Never use unbounded `latest` images/packages in a release. Model code and weights require license/source/checksum records.

### Rule 11 — Module ownership

Teams own exactly the paths in the blueprint. Coordinate changes outside your directory before merge. Shared contracts need contract steward, backend, and all affected consumer/producer approvals. Shared schema changes need backend/database approval. Use CODEOWNERS plus the explicit approval policy in section 9. A student may implement a cross-module fix in one PR, but does not bypass ownership reviews.

### Rule 12 — Consistent naming

| Item | Convention | Example |
|---|---|---|
| Python file/module/function/variable | `snake_case` | `access_decisions.py`, `verify_vehicle_access()` |
| Python class | `PascalCase` | `AccessDecisionService` |
| Python constant | `UPPER_SNAKE_CASE` | `MAX_CLOCK_SKEW_SECONDS` |
| Dart file/variable/class | `snake_case.dart` / `lowerCamelCase` / `PascalCase` | `parking_space.dart`, `spaceId`, `ParkingSpace` |
| HTTP routes | `/api/v1/`, lowercase plural resources, hyphenated multiword segments | `/api/v1/parking-assignments` |
| JSON fields and enum values | `snake_case`, case-sensitive | `vehicle_id`, `review_required` |
| PostgreSQL tables/columns | plural `snake_case` tables, `snake_case` columns | `access_visits`, `entry_confirmed_at` |
| Environment variables | `UPPER_SNAKE_CASE` with module prefix when needed | `BACKEND_API_BASE_URL`, `DEVICE_ID` |
| Git branches | `<type>/<team>/<issue>-<short-topic>` | `feat/backend/42-idempotency` |
| Python/Dart tests | `test_<behavior>.py` / `<behavior>_test.dart` | `test_duplicate_passage.py`, `parking_test.dart` |
| Firmware tests / scenarios | `test_<behavior>.*` / `TNN-short-topic` | `test_scan_debounce.cpp`, `T16-concurrent-allocation` |
| UTC columns/fields | event meaning plus `_at`; no local time suffix | `occurred_at`, `received_at`, `expires_at` |

### Rule 13 — Git and collaboration

Protect `main`: no direct unreviewed pushes, force pushes, or routine bypasses. Use short feature branches, linked issues, reviewed PRs, passing checks, and updated documentation. Require an owner review plus required shared reviewers; authors cannot approve their own work. Commit convention: `feat(backend): enforce passage idempotency`, `fix(mobile): refresh parking on reconnect`, `docs(integration): clarify review flow`.

Update branches from `main` regularly. Resolve conflicts with the affected owner; do not discard another team's code using blanket ours/theirs. Rerun the affected checks after resolution. Contract breaking changes use a new API major/schema major and a coordinated migration plan; additive changes still require compatibility tests. Integration tags use `integration-v0.1.0`, `integration-v0.2.0`, etc.; final controlled demo may use `demo-v1.0.0`. A tag identifies one tested commit, not an arbitrary combination of local directories. Section 9 defines release manifests and approval records.

### Rule 14 — Mock-first development

Every team provides an injected mock mode at the initial dated checkpoint in section 13, sharing the one candidate/approved synthetic fixture set. Mobile must render all seven screens including My Registered Vehicles; desktop all eight, including loading/empty/offline/denied/review states, without a camera. Backend tests consume fake plate/face/RFID/occupancy observations without loading AI models. ESP32 uses a fake backend with pending/allowed/denied/review/timeout responses. AI clients send to a mock backend that validates bodies and simulates retries. Use `DATA_SOURCE=mock|api` for Flutter and `BACKEND_MODE=mock|real` for adapters as proposed flags. Mock authorization endpoints must be disabled in demo mode. Do not ship a mock fallback that grants permission when real networking fails.

### Rule 15 — Integration checkpoints

Integrate throughout the dated milestones in section 13, targeting December 1–7, 2026. The owner's database/backend readiness is a prerequisite for real links; each consumer has a contract/mock gate and a separately authorized real FastAPI gate (section 8). A standalone video or UI screenshot cannot establish integration completion. Capture accepted event IDs, request IDs, server results and persisted effect counts; retain explicit blockers while independent development continues.

### Rule 16 — Error handling

Every module handles invalid input, missing data, network failure, timeout, repeated events, disconnected devices, backend unavailability, and unexpected exceptions. Show actionable UI/device status, record a safe structured log, and use bounded recovery. Never `except: pass`, silently drop queued failures, interpret timeout as permission, or retry every 4xx indefinitely. Section 5 defines retryable statuses and stale-event handling. Camera reconnect must not reuse a prior person's correlation ID. A full local queue raises an alert and stops new automatic attempts; never silently overwrite unacknowledged events.

### Rule 17 — Logging

Emit structured JSON with `timestamp`, `level`, `service`, `environment`, `service_version`, `message_code`, `request_id`, `event_id`, `correlation_id`, `producer_id`, `gate_id`, `lane_id`, `duration_ms`, and `error_code` where relevant. Unavailable fields are null. Use UTC and severity `debug|info|warning|error|critical`. Log lifecycle/transport outcomes and redacted references, not raw request bodies. Never log secrets, plaintext passwords, complete embeddings, face images, full RFID UIDs, unnecessary names/student numbers/plates, or authorization headers. Domain audit trails are access-controlled DB records and are distinct from application logs.

```json
{"timestamp":"2026-10-23T02:15:30Z","level":"info","service":"backend","environment":"test","service_version":"0.2.0","message_code":"OBSERVATION_ACCEPTED","request_id":"90000000-0000-4000-8000-000000000001","event_id":"80000000-0000-4000-8000-000000000001","correlation_id":"70000000-0000-4000-8000-000000000001","producer_id":"plate-entry-01","gate_id":"gate-north","lane_id":"lane-car-in","duration_ms":18,"error_code":null}
```

### Rule 18 — Testing

Require module unit tests, producer/consumer contract tests, mock integration tests, at-home tests, end-to-end workflows and failure-condition tests. Real PostgreSQL transactional tests are future backend-owned checks, not authorized execution in this documentation task. Flutter includes widget/state/navigation tests; firmware includes serialization/debounce/retry/actuation tests; AI includes held-out recognition metrics, unknown/uncertain cases, and camera recovery. Each module documents acceptance criteria and actual CPU/GPU/device conditions. Do not substitute SQLite for PostgreSQL concurrency/constraint acceptance. Each MUST maps to a check or review item, and every failed integration test has an owner/issue. Section 11 supplies the shared at-home suite.

### Rule 19 — Data privacy

Student face images and embeddings are sensitive biometric data. Obtain informed, documented consent before collection, explaining purpose, access, retention, limitations, withdrawal, and deletion contact. The supervisor/privacy custodian approves the retention plan before enrollment; without one use synthetic data only. Separate consent records from source code, use pseudonymous UUID mappings, restrict access by duty, encrypt storage/backups and transport, and minimize collected images. No private datasets, face indexes, signed consent forms, or credentials in public or shared Git, including LFS/issues/CI artifacts.

Proposed prototype default: delete raw capture/debug media within 7 days of evaluation; remove remaining participant images/templates/indexes within 30 days after the final demonstration, or earlier upon withdrawal. Supervisor-approved institutional policy may require a different documented interval; record it before capture, not after. Withdrawal disables recognition/access credentials immediately, queues deletion from live DB, caches, model artifacts and private evidence, and records a nonbiometric deletion receipt. Remove expired data from backups according to a documented purge cycle; keep a deletion ledger and reapply it before a restored backup can serve requests. Audit records retain only the minimum pseudonymous operational facts for the approved period. The privacy custodian verifies deletion completion and access logs. This is a project control policy, not a claim of legal certification.

### Rule 20 — Hardware security

Each scanner/controller authenticates with an individually provisioned credential mapped to its registered device ID and allowed gate/lane/scopes. Use HTTPS/WSS with certificate validation on shared Wi-Fi and demo networks; never disable TLS verification. Loopback-only mocks may use HTTP. A trusted local development CA can support phone/ESP32 testing. Credentials are rotated/revoked independently; lost hardware is disabled. Firmware verifies backend decision ID, correlation, gate, lane, direction, expiry, and one-time actuation. Persist recently consumed decision IDs across reboot or revalidate consumption with backend before actuation; reboot never replays an opening.

No automatic gate approval during network failure. Show pending/offline, keep the simulated barrier inactive, and refer exceptional handling to an authorized guard. Any real campus gate must retain its approved manual/emergency procedure; a prototype controller must not replace it. RFID UID is cloneable evidence, not strong identity security; motorcycle entry additionally requires matching face and backend authorization. Use UID-only exit only within this supervised prototype's approved workflow.

### Rule 21 — Parking rules

Backend reads `building_parking_priorities` on each allocation or from a correctly invalidated backend cache. Seed exactly this matrix:

| Building | 1st | 2nd | 3rd | 4th |
|---|---|---|---|---|
| CET | A | B | C | D |
| REGISTRAR | A | B | C | D |
| STEERHUB | B | A | C | D |
| FITNESS CENTER | B | C | D | A |
| CEAFA | C | D | B | A |
| CICS | C | D | B | A |
| RGR | D | C | B | A |

Require four distinct ranks 1–4 and four distinct lots per building. Missing/invalid rankings fail allocation safely and create an operations alert; never fall back to a hidden code table. Flutter may display the backend's reference data; neither Flutter nor AI maintains an independently editable priority matrix. Stable `building_code` values are the exact names above, including the space in `FITNESS CENTER`; UUIDs remain relational keys.

Current owner-approved compatibility is exclusively `car_only|motorcycle_only`; vehicle type is `car|motorcycle`. The sibling `docs/PARKING_COMPATIBILITY_REQUIREMENTS.md` supersedes older mixed-space examples. ORM/migrations still permit legacy `mixed`, an explicitly unresolved enforcement gap, not permission for new mixed spaces. Keep codes/UUIDs unchanged and never classify by code suffix. Filter inactive zones/spaces, maintenance, occupied, unknown/stale and held/assigned spaces; preserve deterministic selection within existing ranked lots. Any schema correction remains separately owner-approved backend work.

Proposed default is capacity-controlled entry: no compatible space produces `review_required` with `NO_COMPATIBLE_SPACE`, no automatic opening and no visit. A guard cannot approve overcapacity with the normal review endpoint. Changing this policy requires an approved ADR and coordinated tests. Reserve atomically before issuing entry permission; section 4 defines holds, expiry, and departure release. Physical availability and allocation are independent dimensions: releasing an assignment never changes camera occupancy to available.

### Rule 22 — Vehicle authorization

Use a `vehicle_authorizations` join table with active status/validity and audit records. One car may have multiple authorized users; one user may have multiple cars. Use the confirmed 7-participant/8-vehicle synthetic mapping, including U007/V007 and U007/V008, without one-to-one constraints. Do not run real participant seeds/imports from this handoff. Backend checks the recognized user–vehicle link at decision time and again for stale/reviewed attempts. Motorcycle credentials identify a user; backend resolves an authorized motorcycle from that user's links. If several eligible motorcycles make selection ambiguous, require an approved explicit selection/review; never choose the first row. For RFID exit, identify exactly one eligible active motorcycle visit; ambiguity cannot close an arbitrary visit.

Never auto-enroll an observed plate or move an existing plate association when identity conflicts. A correctly recognized face belonging to someone else produces denial/audit, not a vehicle ownership update. Only approved backend-controlled enrollment/import/administration changes the links.

### Rule 23 — Correct car and motorcycle workflows

These sequences are fixed unless an architecture/workflow change is approved by integration lead, backend lead, and affected owners:

| Workflow | Required recognition and checks | After authorization |
|---|---|---|
| Car entry | Plate → face referencing that plate event → active user/vehicle + many-to-many authorization + compatible space hold | Separate entry passage → create visit and activate assignment |
| Car exit | Plate → matching active vehicle visit → exit authorization | Separate departure → close that visit and release assignment |
| Motorcycle entry | RFID → face referencing that scan → identity agreement + active credential/user + authorized motorcycle + compatible space hold | Separate entry passage → create visit and activate assignment |
| Motorcycle exit | RFID → active credential + exactly one eligible active motorcycle visit → exit authorization | Separate departure → close that visit and release assignment |

No face is required on car exit. No OCR or face is required on motorcycle exit. Unknown, revoked, inactive, mismatched, expired, or ambiguous inputs cannot silently advance to permission. Low-confidence recognition may request review. A denied attempt can appear in the review dashboard as an exception, but normal guard review cannot override hard security/integrity failures; see section 7.9.

### Rule 24 — Deployment

Deliver local, test-server, and production-like demo profiles; reviewed migrations, backup/restore, secret injection, device connectivity, health probes, startup/shutdown, and rollback procedures. No gate automation is enabled by default. Section 10 defines the required runbook. A demo release uses a tested image/commit and clean configuration, not a developer's untracked `.env` or database copy.

### Rule 25 — Documentation and handoff

Each team delivers source, README, dependency manifest/lock, configuration template, API/event references, tests, at-home evidence, limitations, integration instructions, responsible team/developer, and version/commit hash. Source must run from the assigned Mother Folder path on a clean checkout. A private chat snippet or ZIP with missing configuration is not a handoff. Canonical module guide filenames and ownership are listed in the blueprint. Complete the team checklist in section 12 and acceptance sign-off in section 14.

## 4. State machines, transactions, and parking concurrency

### 4.1 Separate state dimensions

| Dimension | Allowed values / transitions | Meaning |
|---|---|---|
| Observation persistence | `observation_received` | Validated and durably recorded; no permission implied |
| Attempt processing | `identity_verification_pending` → `authorization_allowed`, `authorization_denied`, or `guard_review_required` | Current attempt's processing state |
| Decision outcome | `allowed`, `denied`, `review_required` | Immutable decision event with reason and expiry where allowed |
| Passage | `physical_passage_confirmed` | Trusted sensor evidence or authenticated guard attestation, separate from opening command |
| Visit | absent → `active` → `closed` | Entry creates; confirmed exit closes |
| Assignment | absent → `held` → `assigned` → `released`; `held` → `released` on timeout/cancel | `held` has no visit yet; `assigned` has active visit |

An attempt can also become `expired` or `cancelled` before passage. New decisions after review are appended with `supersedes_decision_id`; earlier decisions remain in audit history. Only one current effective decision exists per attempt. A denied/expired attempt is never relabeled as a historical success; an approved retry uses a fresh attempt unless the approved review flow explicitly supersedes a still-open review.

### 4.2 Entry transaction boundaries

1. Record observations idempotently and bind only to the correct live attempt.
2. Validate active credential/identity/vehicle authorization, registration/roles, no duplicate active or pending entry, complete priority configuration, and confidence policy. Uncertain identity → review; hard mismatch/revocation → deny.
3. Under one transaction, serialize the relevant user/vehicle/attempt, lock an eligible space, insert a `held` assignment, and record the allowed decision. Commit before sending permission. A second worker must see the hold and cannot use that space or issue a competing permission for the same vehicle.
4. If automatic control is enabled, the controller first claims execution using the proposed actuation endpoint in section 5.1. Backend atomically rechecks permission, capacity, scope, and expiry and marks the decision claimed once. Controller durably records that decision before a single actuation; a failed/uncertain claim produces no movement. This claim is not passage and creates no visit. UI shows authorized/pending passage and a held space.
5. On trusted, timely entry confirmation, lock attempt/decision/hold; reject reused, superseded, expired, wrong-lane/direction, or mismatched evidence. In one transaction record passage, create one active visit, bind the assignment to it as `assigned`, and enqueue notification. Commit before success response.
6. No passage by deadline: expire permission. For an unclaimed decision with no possible passage, release the hold through a backend scheduled worker using row locks. A claimed/possibly actuated decision without confirmed passage instead retains its blocked space and creates a guard reconciliation task; the worker must not make potentially used capacity available. Expiry never creates/closes a visit. Late physical evidence is audited for reconciliation; it cannot silently reopen an expired attempt or assign a now-reused space.

### 4.3 Exit transaction boundaries

An allowed exit decision references the exact active visit. Until departure confirmation, that visit and assignment remain active. A valid confirmation locks the visit/assignment, records passage, closes the visit, releases the assignment, and creates notification intent in one transaction. Replaying it returns the stored result. Occupancy remains unchanged until a fresh occupancy observation says otherwise. An exit authorization expiry does not close the visit.

### 4.4 Concurrency and notification reliability

Use database row locking/serializable operations and constraints, not Python process locks. A suitable allocation approach is ranked lot iteration with `SELECT ... FOR UPDATE SKIP LOCKED` on eligible spaces, deterministic ordering, and a partial unique index excluding more than one `held|assigned` assignment per space. Recheck eligibility while locked; retry bounded serialization/unique conflicts against the remaining candidates. Lock ordering must be consistent across allocation, confirmation, expiry, and occupancy reconciliation. Tests run multiple workers/connections against PostgreSQL.

Use a transactional outbox or equivalent durable post-commit notification mechanism. A database rollback sends no successful WS update. A process crash after commit must allow missed notifications to be replayed/refetched without repeating allocation or actuation. Idempotency receipt, domain changes, and outbox intent must commit together where they are one command. An assignment cannot outlive its referential visit state without an explicit held/expired condition.

### 4.5 Occupancy conflicts

Persist physical `available|occupied|unknown`, confidence, source event/time, and freshness independently from assignment state. Only the configured authoritative camera for a space may update it. Track `boot_id` and monotonic `sequence_number` per device stream; reject or archive out-of-order state updates without overwriting newer state. A registered heartbeat establishes a new boot epoch; old-boot replay must not replace current state.

Occupied during a hold, stale camera coverage, or contradictory observations creates a conflict/review. Invalidate the unconsumed permission and release/reallocate the hold transactionally only while no actuation/passage is in progress. After actuation begins or passage is uncertain, freeze automatic reassignment and require reconciliation; never promise a second space/permission blindly. For an already active visit, mark a conflict and retain assignment/visit until an authorized reconciliation/reassignment operation. Occupancy alone neither closes visits nor clears assignments. Unknown/stale spaces are not allocatable.

A fresh occupied observation at an already assigned space is normally expected. Occupancy AI cannot identify which authorized vehicle occupies it, so that observation alone is not proof of an identity conflict. Unknown/stale monitoring reduces certainty; use actual contradictory evidence or guard investigation before attributing a conflict to a person.

### 4.6 Proposed configurable timing defaults

| Setting | Proposed test/demo default | Required behavior |
|---|---|---|
| Attempt lifetime | 60 seconds | Server deadline; no reuse by another subject |
| Allowed decision validity | 20 seconds | Must fit inside attempt lifetime |
| Entry hold lifetime | 30 seconds | At least decision validity; bounded by attempt lifetime |
| Heartbeat interval / offline threshold | 10 / 30 seconds | Backend uses received time; threshold configurable |
| Occupancy freshness | 30 seconds | Stale becomes effective unknown |
| Clock skew | 5 seconds | Record drift; no unsafe authorization from unsynchronized clock |
| Client connect / response timeout | 3 / 5 seconds | Never interpret timeout as permission |

Persist applied policy/threshold versions with decisions. Calibrate recognition thresholds on held-out data; no universal OCR/face threshold is assumed here. A model/version mismatch or absent approved calibration requires review/degraded state.

## 5. Shared transport, sessions, security, and delivery contract (proposal)

### 5.1 Endpoint register — all paths pending OpenAPI approval

| Method and suggested path | Caller / scope | Request and result |
|---|---|---|
| `POST /api/v1/auth/login` | Student/guard/admin account | JSON `username`, `password` → token/session schema; generic invalid-login response |
| `POST /api/v1/auth/refresh` | Valid refresh session | Rotate refresh token, issue access token; revoke replayed refresh session |
| `POST /api/v1/auth/logout` | Authenticated account | Revoke refresh session; return `200` envelope |
| `GET /api/v1/me` | Any account | Own profile, building, authorized vehicles, campus status |
| `GET /api/v1/me/access-visits` | Student self | Own paginated visits/attempt summaries only |
| `GET /api/v1/me/parking-assignment` | Student self | Own current assignment or `data: null` |
| `GET /api/v1/parking-availability` | Authenticated account | Sanitized lot/space availability and freshness, no other students' details |
| `GET /api/v1/building-parking-priorities` | Authenticated account | Backend's seven configured rankings from DB |
| `POST /api/v1/access-attempts` | Registered gate orchestrator / authorized guard | Session bootstrap below; `201` |
| `GET /api/v1/access-attempts/{correlation_id}` | Bound device or authorized guard | Processing state + current decision event/expiry; `200` |
| `POST /api/v1/access-attempts/{correlation_id}/actuations` | Bound controller, `gate:actuate` | One-time execution claim; required only if automatic gate simulation is enabled |
| `POST /api/v1/access-attempts/{correlation_id}/cancel` | Bound orchestrator/guard | Idempotent cancel before actuation/passage; audit and release safe hold |
| `GET /api/v1/devices/me/capture-tasks` | Registered face device | Assigned live attempts and triggering observation IDs; short polling |
| `POST /api/v1/observations/plates` | Plate device, `observations:plate` | Section 7.1 event → durable receipt `202` |
| `POST /api/v1/observations/faces` | Face device, `observations:face` | Section 7.2 event → receipt `202` |
| `POST /api/v1/observations/rfid` | RFID device, `observations:rfid` | Section 7.3 event → receipt `202` |
| `POST /api/v1/observations/occupancy` | Space-mapped occupancy device | Section 7.8 event → receipt `202` |
| `POST /api/v1/passages/entries` | Bound sensor device or passage-enabled guard | Section 7.5 → committed visit/assignment receipt `200` |
| `POST /api/v1/passages/exits` | Bound sensor device or passage-enabled guard | Section 7.6 → committed closure/release receipt `200` |
| `GET /api/v1/parking-assignments/{assignment_id}` | Self-owner / guard/admin | Section 7.7 event projection, with permissions |
| `GET /api/v1/access-visits/{visit_id}` | Self-owner / guard/admin | Visit projection and confirmed passage timestamps |
| `GET /api/v1/guard-reviews` | Guard/admin | Paginated review/exception queue |
| `POST /api/v1/guard-reviews` | Guard/admin, `reviews:write` | Section 7.9 event; append review record `201` |
| `POST /api/v1/devices/heartbeats` | Registered device | Section 7.10 event → receipt `202` |
| `GET /api/v1/devices` | Guard/admin | Device state, last received heartbeat, drift/degradation |
| `GET /api/v1/admin/audit-logs` | Admin, `audit:read` | Paginated redacted audit records |
| `GET /api/v1/dashboard` | Guard/admin | Counts, events, pending reviews, parking summary |
| `WS /api/v1/ws/updates` | Authenticated scoped account | Section 7.11 invalidation updates; WSS on shared networks |

Every one of the 28 rows above is `PROPOSED_PENDING_APPROVAL`, with its business/WS handler absent in the inspected sibling routers. The two actual health routes and six gated participant operations are documented separately in the central register. These are minimum suggested surfaces, not permission to implement unspecified wire formats. The [central register](../DEVELOPER_HANDOFF/02_INTEGRATION_CONTRACTS.md) supplies their single candidate DTO/filter definitions and source-verified participant/health status. Read/login/pagination/refresh/handshake DTOs must also be specified in OpenAPI before their real integration. Use `limit` integer 1–100 (default 20) and opaque optional `cursor` for proposed list pagination; results use `data.items` and nullable `data.next_cursor`. Do not expose a route that lets clients post an official access decision, create an assignment directly, or mutate visits outside passage/reconciliation services.

### 5.2 Session bootstrap and face dispatch

Proposed bootstrap JSON has exactly required `gate_id` string, `lane_id` string, `direction` enum `entry|exit`, and `vehicle_type` enum `car|motorcycle`. Authenticated principal must be registered for that combination. Send `Idempotency-Key: <UUID>` for bootstrap and other non-event mutation commands. Example:

```json
{"gate_id":"gate-north","lane_id":"lane-car-in","direction":"entry","vehicle_type":"car"}
```

Successful `201` response `data`:

```json
{"correlation_id":"70000000-0000-4000-8000-000000000001","gate_id":"gate-north","lane_id":"lane-car-in","direction":"entry","vehicle_type":"car","state":"identity_verification_pending","created_at":"2026-10-23T02:15:00Z","expires_at":"2026-10-23T02:16:00Z"}
```

Backend returns `409 LANE_BUSY` if another live subject occupies the lane. The same bootstrap key/body replays the same attempt. Car initiator is the plate adapter; motorcycle initiator is the RFID adapter. Backend waits for the plate/RFID observation before issuing a face capture task, preserving the required sequence. The task has required `correlation_id`, `trigger_event_id`, `gate_id`, `lane_id`, `direction: entry`, and `expires_at`; all UUID/string/time types match the common schema. Devices poll only their assigned tasks every proposed 500 ms while active; a repeated task is not a new subject. No face task exists for either exit workflow.

Bound RFID/controller devices poll attempt state while pending; the initial scan acknowledgment is never permission. On `allowed`, controller verifies scope/expiry and records one-time actuation. Passage source is separately trusted. In a no-sensor home demo, a guard clicks an explicit confirmation after simulated movement; servo motion or an HTTP success cannot synthesize passage.

For an enabled controller, the proposed actuation claim body has exactly `decision_id` UUID and `expected_attempt_version` positive integer, with `Idempotency-Key`. Its `200` response data contains `decision_id`, `correlation_id`, `claimed_by` stable device ID, `claimed_at` UTC, and `expires_at` UTC. Lock/revalidate the current decision and assignment before claiming. Another controller/decision/version or a stale claim returns `409 PASSAGE_STATE_CONFLICT`/`STALE_VERSION` as appropriate; same key/body replays its stored receipt. Claims freeze automatic reallocation until passage or reconciliation. Controller checks expiry even for a replayed receipt and uses its persistent consumed-decision journal to avoid repeated movement. This is a command receipt, not a twelfth event format or physical confirmation. Guard-only home testing can leave this optional interface disabled and attest a witnessed simulated passage directly.

### 5.3 Event envelope, types, and idempotency

All eleven event types in section 7 use one envelope. `producer_id` is the stable registered **device ID** for device/AI events, `backend-main` for backend outputs, and `desktop-guard-01` for a registered authenticated guard client. No second `device_id` alias is sent on the same envelope. Logs/resources may refer to that identity as a device; the wire field remains `producer_id`. An authenticated service identity must be bound to the claimed producer; changing the field cannot impersonate another device.

Required common fields: `schema_version` string literal `1.0.0`, `event_id` UUID, `event_type` enum below, `occurred_at` UTC string, `producer_id` stable string, `correlation_id` UUID or null, and `data` typed object. No unknown top-level or body fields. Optional body fields may be omitted only as specified; null is valid only when explicitly allowed. JSON numbers must be finite; booleans are not numbers. No image bytes or embeddings in these events. Use authorized short-lived evidence access via backend if needed; that separate interface requires review.

Proposed `contracts/events/v1/common.schema.json` (header validation; each typed schema additionally constrains `data`):

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$defs": {
    "uuid": {"type":"string","format":"uuid","pattern":"^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$"},
    "nullable_uuid": {"anyOf":[{"$ref":"#/$defs/uuid"},{"type":"null"}]},
    "utc": {"type":"string","format":"date-time","pattern":"Z$"},
    "nullable_utc": {"anyOf":[{"$ref":"#/$defs/utc"},{"type":"null"}]},
    "stable_id": {"type":"string","pattern":"^[a-z0-9][a-z0-9_-]{2,63}$"},
    "confidence": {"type":"number","minimum":0,"maximum":1},
    "nullable_confidence": {"anyOf":[{"$ref":"#/$defs/confidence"},{"type":"null"}]}
  },
  "type":"object",
  "additionalProperties":false,
  "required":["schema_version","event_id","event_type","occurred_at","producer_id","correlation_id","data"],
  "properties":{
    "schema_version":{"const":"1.0.0"},
    "event_id":{"$ref":"#/$defs/uuid"},
    "event_type":{"enum":["plate_observation","face_observation","rfid_scan","access_decision","entry_confirmation","exit_confirmation","parking_assignment","occupancy_observation","guard_review","device_heartbeat","realtime_update"]},
    "occurred_at":{"$ref":"#/$defs/utc"},
    "producer_id":{"$ref":"#/$defs/stable_id"},
    "correlation_id":{"$ref":"#/$defs/nullable_uuid"},
    "data":{"type":"object"}
  }
}
```

Schema snippets in section 7 are complete candidate typed schemas referencing this sibling file. `allOf` applies header requirements and the event-specific constraints together; each body disallows extra fields. The approved HTTP/WS contract must reference the typed schema, never only the common header. For multi-event consumers use a `oneOf` over those typed schemas. Enable format validation explicitly; a regex ending in `Z` alone does not validate dates. Require nonnull correlation for gate-related events as stated below. Database/business rules supplement structural validation, with tests for both.

For event POSTs, `event_id` is the idempotency key and is globally unique. Persist a canonical payload hash, authenticated producer, and original result in the same transaction as the event/command effects. JSON key order/insignificant whitespace do not change canonical content. Same ID, same producer, same canonical content → `200`, `meta.idempotent_replay: true`, original result, no additional effect. Same ID with changed content/producer → `409 EVENT_ID_CONFLICT`. Exact replay of an old receipt may be acknowledged after attempt expiry but can never repeat permission/actuation or bypass expiry checks. Store idempotency receipts through at least the full 40-day prototype retry/audit window; any shorter production retention requires explicit compatibility policy. Non-event command keys are scoped to authenticated principal + method/path and retained over the same documented retry window.

Do not confuse capture debounce with server idempotency. Multi-frame capture of one encounter normally emits one observation; a genuinely new capture/event has a new UUID. Client retries preserve the original UUID and timestamp. Backend may acknowledge an observation whose business result is denied; delivery success and authorization success are independent.

### 5.4 Retry/recovery policy

- Retry connection failure, timeout, `408`, `429`, `502`, `503`, and `504` using the same payload/key. For `500`, query known receipt/state then retry safely under the same idempotency policy. A timeout may have happened after commit.
- Proposed backoff is 1, 2, 4, 8, then 16 seconds with random jitter, maximum five automatic attempts; honor `Retry-After`. Cap foreground attempts at the session/decision deadline. A durable queue may retain late evidence for audit, but must not turn it into fresh permission.
- `401`: refresh an account session once, or flag device provisioning failure. `403`, `404`, `409`, `410`, `422`: stop automatic resubmission; show the documented reason and use explicit recovery. A duplicate accepted receipt is success, not an exception. Transient allocation races are retried inside backend service bounds, not by resending a new scan UUID.
- AI/ESP32 queues have bounded capacity, protected local storage, original IDs/time, and explicit pending/failed counters. Queue saturation/disconnection alerts the guard. Never queue an opening command for later actuation.
- On reconnect/restart, query attempt state; expire stale captures; obtain a new attempt for a new physical subject. Flutter marks cached data stale, reconnects with bounded jitter, and fetches authoritative snapshots before presenting the live state again.

### 5.5 Access control

Students can read only their own profile/history/assignment and sanitized availability. Self-history filtering uses the visit/attempt's user identity, not merely permission to use a shared vehicle; car co-authorization does not expose another driver's visits. Guards may monitor and perform explicitly scoped reviews/passage attestations; admins manage approved configuration and audit visibility. Backend enforces every permission and resource ownership regardless of UI visibility. Device tokens cannot call student/admin endpoints or another producer's event type. Approved enrollment is offline/backend-controlled, not public registration or Flutter facial enrollment.

For WebSockets use a secure supported authorization header or one-time short-lived handshake ticket defined in OpenAPI; do not put a reusable bearer token in a URL. Authenticate handshake, apply per-user/role subscription filtering, expire sessions, and resync on reconnect. Reject attempts to subscribe to another student's resources. HTTP login must use generic errors and secure password hashing/session controls; exact token lifetime and refresh DTOs are contract-review items, not client guesses.

## 6. Standard HTTP responses and domain reasons (proposal)

### 6.1 Envelope

Every proposed business JSON HTTP response, including candidate errors, has required `ok` boolean, `data` object/array/null, `error` object/null, and `meta` object. On success `ok=true,error=null`; on failure `ok=false,data=null`. `meta` has exactly `request_id` UUID, `timestamp` UTC, `contract_version` string, `idempotent_replay` boolean. An error has exactly `code` string, `message` string, and `details` array of `{field: string|null, code: string, message: string}`. Do not return raw framework exception bodies. Unknown/optional read values follow their approved DTOs; `null` does not automatically mean a 404.

Observation accepted (`202`; RFID, plate, face, occupancy, and heartbeat transport receipts share this shape):

```json
{"ok":true,"data":{"event_id":"80000000-0000-4000-8000-000000000001","correlation_id":"70000000-0000-4000-8000-000000000001","state":"observation_received"},"error":null,"meta":{"request_id":"90000000-0000-4000-8000-000000000001","timestamp":"2026-10-23T02:15:30Z","contract_version":"1.0.0","idempotent_replay":false}}
```

Exact replay of that event (`200`; original receipt data, new request UUID/time):

```json
{"ok":true,"data":{"event_id":"80000000-0000-4000-8000-000000000001","correlation_id":"70000000-0000-4000-8000-000000000001","state":"observation_received"},"error":null,"meta":{"request_id":"90000000-0000-4000-8000-000000000002","timestamp":"2026-10-23T02:15:31Z","contract_version":"1.0.0","idempotent_replay":true}}
```

`DUPLICATE_EVENT` is the log/message code for this success case; it is not an HTTP error and does not alter the original response data. A confirmation's success `data` has exactly `event_id`, `correlation_id`, `visit_id`, `visit_status: active|closed`, `assignment_id`, `assignment_status: assigned|released`. Replays return the original committed result. The candidate attempt GET returns the typed Attempt DTO in the central register, including `current_decision` as the section 7.4 event or null; HTTP response envelope, Attempt DTO and nested event are separate layers.

### 6.2 Error catalog

Messages below are the default public strings. Clients use `code`. `details` localizes field-specific information without exposing credentials or conflicting records.

| HTTP | Code | Exact default message | Action |
|---|---|---|---|
| 422 | `VALIDATION_ERROR` | Request validation failed. | Fix type/required field/unknown field/invalid UTC |
| 401 | `UNAUTHORIZED` | Authentication is required or invalid. | Authenticate; use `WWW-Authenticate: Bearer` where applicable |
| 403 | `FORBIDDEN` | You are not permitted to perform this operation. | Stop; permissions must change through administration |
| 404 | `RESOURCE_NOT_FOUND` | The requested resource was not found. | Check authorized resource reference |
| 409 | `EVENT_ID_CONFLICT` | Event ID was already used with different content. | Investigate producer bug; do not silently mint a new ID |
| 409 | `DATABASE_CONFLICT` | The operation conflicts with current system state. | Refetch; explicit new action when appropriate |
| 409 | `LANE_BUSY` | Another access attempt is active in this lane. | Wait for lane clear/cancel through backend |
| 409 | `PASSAGE_STATE_CONFLICT` | Passage cannot be applied to the current decision or visit. | Guard reconciliation; no partial updates |
| 409 | `STALE_VERSION` | The resource changed; refresh before continuing. | Refetch and submit an explicit reviewed action |
| 410 | `ATTEMPT_EXPIRED` | The access attempt has expired. | Clear subject/session and begin a new attempt |
| 429 | `RATE_LIMITED` | Too many requests; retry later. | Honor `Retry-After` |
| 500 | `INTERNAL_ERROR` | An unexpected backend error occurred. | Record request UUID; safe retry policy |
| 503 | `SERVICE_UNAVAILABLE` | The backend is temporarily unavailable. | Fail closed; bounded retry |

Complete representative error envelope:

```json
{"ok":false,"data":null,"error":{"code":"VALIDATION_ERROR","message":"Request validation failed.","details":[{"field":"occurred_at","code":"INVALID_UTC_TIMESTAMP","message":"Expected a UTC timestamp ending in Z."}]},"meta":{"request_id":"90000000-0000-4000-8000-000000000003","timestamp":"2026-10-23T02:15:30Z","contract_version":"1.0.0","idempotent_replay":false}}
```

For each row below, wrap the exact `error` example in that same complete envelope with `ok:false,data:null`, a new request UUID/server time, and `idempotent_replay:false`. These are concrete examples of the other major error responses; no different wrapper is introduced.

| Situation | HTTP | `error` example |
|---|---|---|
| Missing/expired API token | 401 | `{"code":"UNAUTHORIZED","message":"Authentication is required or invalid.","details":[]}` |
| Student posts guard review | 403 | `{"code":"FORBIDDEN","message":"You are not permitted to perform this operation.","details":[]}` |
| Inaccessible/missing visit resource read | 404 | `{"code":"RESOURCE_NOT_FOUND","message":"The requested resource was not found.","details":[]}` |
| Event UUID reused with different plate | 409 | `{"code":"EVENT_ID_CONFLICT","message":"Event ID was already used with different content.","details":[]}` |
| Duplicate/conflicting official record edit | 409 | `{"code":"DATABASE_CONFLICT","message":"The operation conflicts with current system state.","details":[]}` |
| Passage against expired/superseded decision | 409 | `{"code":"PASSAGE_STATE_CONFLICT","message":"Passage cannot be applied to the current decision or visit.","details":[]}` |
| Unexpected exception | 500 | `{"code":"INTERNAL_ERROR","message":"An unexpected backend error occurred.","details":[]}` |
| Database/worker readiness failure | 503 | `{"code":"SERVICE_UNAVAILABLE","message":"The backend is temporarily unavailable.","details":[]}` |

Authorization outcomes are domain data delivered with HTTP `200` when read, not `401/403` transport errors. Observation POSTs still return `202` receipts. Unknown credentials, mismatches, and absent active visits must create an audited decision with the following exact reason codes/messages in its `data` body:

| Outcome | `reason_code` | `reason_message` | Example |
|---|---|---|---|
| `allowed` | `AUTHORIZED` | Identity and access checks passed. | Known plate + authorized face; or valid active-visit exit |
| `denied` | `UNKNOWN_CREDENTIAL` | The presented credential is not registered. | Unknown normalized plate or RFID UID |
| `denied` | `CREDENTIAL_REVOKED` | The presented credential is revoked. | Revoked motorcycle RFID |
| `denied` | `IDENTITY_MISMATCH` | The recognized identity does not match the required authorization. | RFID user differs from face; unauthorized car driver |
| `denied` | `USER_INACTIVE` | The user is not active for campus access. | Disabled participant |
| `denied` | `VEHICLE_INACTIVE` | The vehicle is not active for campus access. | Disabled vehicle |
| `denied` | `ACTIVE_VISIT_NOT_FOUND` | No eligible active visit exists for this exit. | Exit before entry |
| `denied` | `DUPLICATE_ACTIVE_VISIT` | An active or pending entry already exists. | New entry event while already inside/holding permission |
| `review_required` | `IDENTITY_UNCERTAIN` | Recognition requires guard verification. | Unreadable plate, unknown face, multiple faces, low confidence |
| `review_required` | `NO_COMPATIBLE_SPACE` | No compatible parking space is currently available. | All compatible lots unavailable |
| `review_required` | `OCCUPANCY_CONFLICT` | Physical occupancy conflicts with the parking assignment. | Space becomes occupied during a hold |
| `review_required` | `CONFIGURATION_INVALID` | Required system configuration is incomplete or invalid. | Missing building ranking/model calibration |
| `review_required` | `AMBIGUOUS_VEHICLE` | More than one eligible vehicle or visit requires selection. | RFID user has multiple eligible motorcycles/visits |
| `denied` | `GUARD_DENIED` | An authorized guard denied this attempt. | Recorded review denial |

An exact-match unknown plate is `UNKNOWN_CREDENTIAL`; unreadable OCR is `IDENTITY_UNCERTAIN`. A face recognition result of unknown/uncertain is reviewed rather than fabricating a user ID. Preserve detailed internal policy facts in restricted audit records. Student-facing history must not reveal the identity another face/credential matched.

Concrete domain examples (the same `access_decision` shape in section 7.4, shown here as body projections):

```json
[
  {"outcome":"denied","reason_code":"UNKNOWN_CREDENTIAL","reason_message":"The presented credential is not registered."},
  {"outcome":"denied","reason_code":"IDENTITY_MISMATCH","reason_message":"The recognized identity does not match the required authorization."},
  {"outcome":"denied","reason_code":"ACTIVE_VISIT_NOT_FOUND","reason_message":"No eligible active visit exists for this exit."},
  {"outcome":"review_required","reason_code":"NO_COMPATIBLE_SPACE","reason_message":"No compatible parking space is currently available."}
]
```

These projections are explanatory examples, not a second accepted decision payload. Full events must supply every required section 7.4 field, with null unavailable identifiers and `expires_at:null` for nonallowed outcomes, retaining the schema-required field.

## 7. Minimum shared event interfaces (one proposed contract set)

Each numbered interface supplies producer, consumer, trigger, schema, validations, error/retry rules, full synthetic payload, and workflow. The common envelope, response catalog, and retry/idempotency rules apply to all eleven. Candidate schemas below are intended for the exact filenames in the blueprint; they are documentation until promoted and approved. The review revision is CANDIDATE-2026-10-30.2; `schema_version:1.0.0` remains a provisional literal. The sibling's twelve proposed schema files exist and were compared to these excerpts; no files under contracts/ are created/modified by this handoff. `$ref` paths resolve relative to `contracts/events/v1/`. UUID examples are synthetic. Times are illustrative; a live test runner must refresh them and obtain a live correlation UUID.

### 7.1 Plate recognition result — `plate_observation.schema.json`

**Producer:** registered plate AI adapter. **Consumer:** backend observation/correlation service. **Trigger:** consolidated car plate capture after bootstrap, on entry or exit. **Workflow:** car entry first factor; car exit sole recognition factor. Suggested POST: `/api/v1/observations/plates`.

All body fields below except `processing_duration_ms` are required. `plate_text` is null only for unreadable input; detector/OCR confidence may be null when unavailable. `recognized` requires nonnull plate and both confidences; `uncertain` preserves a candidate if available; backend applies its calibrated policy and re-normalizes before lookup. ASCII uppercase with whitespace/separators removed is the proposed normalized form; do not silently replace ambiguous O/0 characters. Vehicle must be a car and registered camera direction must match the attempt. Unknown exact plate is a business denial; structural/correlation failures are `422/403/409/410`. Delivery is `202`; exact replay `200`; no direct gate permission.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"plate_observation"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["gate_id","lane_id","direction","recognition_status","plate_text","detection_confidence","ocr_confidence","model_version","threshold_config_version"],
      "properties":{
        "gate_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "lane_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "direction":{"enum":["entry","exit"]},
        "recognition_status":{"enum":["recognized","uncertain","unreadable"]},
        "plate_text":{"anyOf":[{"type":"string","pattern":"^[A-Z0-9]{2,12}$"},{"type":"null"}]},
        "detection_confidence":{"$ref":"common.schema.json#/$defs/nullable_confidence"},
        "ocr_confidence":{"$ref":"common.schema.json#/$defs/nullable_confidence"},
        "model_version":{"type":"string","minLength":1,"maxLength":100},
        "threshold_config_version":{"type":"string","minLength":1,"maxLength":100},
        "processing_duration_ms":{"type":"integer","minimum":0,"maximum":60000}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000001","event_type":"plate_observation","occurred_at":"2026-10-23T02:15:02Z","producer_id":"plate-entry-01","correlation_id":"70000000-0000-4000-8000-000000000001","data":{"gate_id":"gate-north","lane_id":"lane-car-in","direction":"entry","recognition_status":"recognized","plate_text":"DEMO001","detection_confidence":0.98,"ocr_confidence":0.96,"model_version":"plate-demo-1","threshold_config_version":"plate-policy-1","processing_duration_ms":180}}
```

### 7.2 Face recognition result — `face_observation.schema.json`

**Producer:** registered face AI adapter with a scoped, versioned enrollment cache. **Consumer:** backend identity verification service. **Trigger:** assigned entry capture task referencing an accepted plate/RFID observation. **Workflow:** car and motorcycle entry only. Suggested POST: `/api/v1/observations/faces`.

All listed fields are required except `processing_duration_ms`. `user_id` refers to official UUIDs, never a name/building predicted by the model. `matched` requires nonnull user/template/score and exactly one face; other statuses require null user/template. Score is raw cosine similarity in [-1,1], not a probability. Keep model, embedding/template compatibility, and calibrated threshold version consistent. Multiple faces, no face, or unknown/uncertain result cannot authorize. Backend checks the template really belongs to the claimed active user, the trigger is in the same attempt, and the device was dispatched that task. Invalid references fail without cross-pairing. Transport uses `202/200`; uncertainty creates review. Retries preserve the exact original event.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"face_observation"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["gate_id","lane_id","direction","trigger_event_id","recognition_status","user_id","face_template_id","face_count","similarity_metric","similarity_score","model_version","threshold_config_version"],
      "properties":{
        "gate_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "lane_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "direction":{"const":"entry"},
        "trigger_event_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "recognition_status":{"enum":["matched","unknown","uncertain","no_face","multiple_faces"]},
        "user_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "face_template_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "face_count":{"type":"integer","minimum":0,"maximum":100},
        "similarity_metric":{"const":"cosine_similarity"},
        "similarity_score":{"type":["number","null"],"minimum":-1,"maximum":1},
        "model_version":{"type":"string","minLength":1,"maxLength":100},
        "threshold_config_version":{"type":"string","minLength":1,"maxLength":100},
        "processing_duration_ms":{"type":"integer","minimum":0,"maximum":60000}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000002","event_type":"face_observation","occurred_at":"2026-10-23T02:15:04Z","producer_id":"face-entry-01","correlation_id":"70000000-0000-4000-8000-000000000001","data":{"gate_id":"gate-north","lane_id":"lane-car-in","direction":"entry","trigger_event_id":"80000000-0000-4000-8000-000000000001","recognition_status":"matched","user_id":"10000000-0000-4000-8000-000000000001","face_template_id":"11000000-0000-4000-8000-000000000001","face_count":1,"similarity_metric":"cosine_similarity","similarity_score":0.81,"model_version":"face-demo-1","threshold_config_version":"face-policy-1"}}
```

### 7.3 RFID scan — `rfid_scan.schema.json`

**Producer:** authenticated ESP32 RFID adapter. **Consumer:** backend credential/correlation service. **Trigger:** debounced scan after motorcycle attempt bootstrap. **Workflow:** motorcycle entry initiates face task; motorcycle exit verifies active visit without face/OCR. Suggested POST: `/api/v1/observations/rfid`.

All body fields are required. Normalize UID as uppercase hex without colons/spaces, preserving leading zeros. Proposed supported lengths are 4, 7, or 10 bytes. Backend looks up an active credential; the scanner never asserts `user_id`. Keep UID out of ordinary logs. Unknown/revoked/identity mismatch are business decisions. `202` means wait/query; it never means open. A held card is one encounter; retry the same event after network uncertainty, and never replay expired approval. Guard must investigate ambiguity rather than guessing a motorcycle.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"rfid_scan"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["gate_id","lane_id","direction","rfid_uid","reader_model","firmware_version"],
      "properties":{
        "gate_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "lane_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "direction":{"enum":["entry","exit"]},
        "rfid_uid":{"type":"string","pattern":"^(?:[0-9A-F]{8}|[0-9A-F]{14}|[0-9A-F]{20})$"},
        "reader_model":{"type":"string","minLength":1,"maxLength":64},
        "firmware_version":{"type":"string","minLength":1,"maxLength":64}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000003","event_type":"rfid_scan","occurred_at":"2026-10-23T02:20:02Z","producer_id":"rfid-entry-01","correlation_id":"70000000-0000-4000-8000-000000000002","data":{"gate_id":"gate-north","lane_id":"lane-moto-in","direction":"entry","rfid_uid":"04A1B2C3","reader_model":"rc522","firmware_version":"rfid-demo-1"}}
```

### 7.4 Combined access decision — `access_decision.schema.json`

**Producer:** backend only. **Consumer:** bound controller, guard desktop, scoped mobile projection. **Trigger:** required observations/visit checks complete, or a reviewed attempt is re-evaluated. **Workflow:** all four access flows. Read via attempt GET, or a realtime hint followed by GET. Clients cannot POST this event.

All fields are required, including nullable identifiers. `decision_id` equals this event's `event_id` and is immutable. Evidence IDs are unique accepted source events from the same attempt, including a valid review when relevant. The reason code/message pair must match section 6. Allowed entry requires nonnull user/vehicle/assignment, null visit before passage, and future `expires_at`. Allowed exit requires active `visit_id`, its current assignment, and future expiry. Denied/review results have `expires_at:null`; they cannot actuate a gate. `supersedes_decision_id` is null initially; subsequent approved re-evaluation appends a decision and increments `attempt_version`. Stale/superseded decisions are never usable. Backend revalidates all invariants before review-based permission.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"access_decision"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["decision_id","gate_id","lane_id","direction","vehicle_type","outcome","reason_code","reason_message","user_id","vehicle_id","visit_id","assignment_id","evidence_event_ids","expires_at","supersedes_decision_id","attempt_version","policy_version"],
      "properties":{
        "decision_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "gate_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "lane_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "direction":{"enum":["entry","exit"]},
        "vehicle_type":{"enum":["car","motorcycle"]},
        "outcome":{"enum":["allowed","denied","review_required"]},
        "reason_code":{"enum":["AUTHORIZED","UNKNOWN_CREDENTIAL","CREDENTIAL_REVOKED","IDENTITY_MISMATCH","USER_INACTIVE","VEHICLE_INACTIVE","ACTIVE_VISIT_NOT_FOUND","DUPLICATE_ACTIVE_VISIT","IDENTITY_UNCERTAIN","NO_COMPATIBLE_SPACE","OCCUPANCY_CONFLICT","CONFIGURATION_INVALID","AMBIGUOUS_VEHICLE","GUARD_DENIED"]},
        "reason_message":{"type":"string","minLength":1,"maxLength":256},
        "user_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "vehicle_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "visit_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "assignment_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "evidence_event_ids":{"type":"array","minItems":1,"maxItems":8,"uniqueItems":true,"items":{"$ref":"common.schema.json#/$defs/uuid"}},
        "expires_at":{"$ref":"common.schema.json#/$defs/nullable_utc"},
        "supersedes_decision_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "attempt_version":{"type":"integer","minimum":1},
        "policy_version":{"type":"string","minLength":1,"maxLength":100}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000004","event_type":"access_decision","occurred_at":"2026-10-23T02:15:05Z","producer_id":"backend-main","correlation_id":"70000000-0000-4000-8000-000000000001","data":{"decision_id":"80000000-0000-4000-8000-000000000004","gate_id":"gate-north","lane_id":"lane-car-in","direction":"entry","vehicle_type":"car","outcome":"allowed","reason_code":"AUTHORIZED","reason_message":"Identity and access checks passed.","user_id":"10000000-0000-4000-8000-000000000001","vehicle_id":"20000000-0000-4000-8000-000000000001","visit_id":null,"assignment_id":"40000000-0000-4000-8000-000000000001","evidence_event_ids":["80000000-0000-4000-8000-000000000001","80000000-0000-4000-8000-000000000002"],"expires_at":"2026-10-23T02:15:25Z","supersedes_decision_id":null,"attempt_version":3,"policy_version":"access-policy-1"}}
```

An allowed decision received twice must never actuate twice. Consumer failure or expiry requires refetch/reconciliation; it does not alter historical decision data.

### 7.5 Entry confirmation — `entry_confirmation.schema.json`

**Producer:** trusted bound passage sensor, or authenticated guard with passage-attestation permission. **Consumer:** backend passage/visit transaction service. **Trigger:** actual crossing or explicitly witnessed simulated crossing, after allowed entry. **Workflow:** both entry types. Suggested POST: `/api/v1/passages/entries`.

All fields except `notes` are required. `notes` is mandatory by business validation for `guard_attestation`; guard identity is derived from the authenticated account and audited. `mock_sensor` is accepted only in isolated local/test mode with a mock credential, never demo. `passage_reference` is a device-generated stable crossing identifier, unique per producer; both event ID and `(producer_id,passage_reference)` are deduplicated to prevent a new UUID duplicating the crossing. Same crossing reference with a different event UUID returns `409 PASSAGE_STATE_CONFLICT`; retrying the original event returns its stored result. Gate/lane, time, current decision, assignment hold, and correlation must agree. `confirmed_at` cannot be a future/expired authorization bypass. A stale or inconsistent passage returns `409 PASSAGE_STATE_CONFLICT` and reconciliation, with no partial visit. Success `200` occurs only after atomic visit creation/assignment activation; exact replay `200` returns stored IDs.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"entry_confirmation"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["decision_id","gate_id","lane_id","confirmed_at","confirmation_source","passage_reference"],
      "properties":{
        "decision_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "gate_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "lane_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "confirmed_at":{"$ref":"common.schema.json#/$defs/utc"},
        "confirmation_source":{"enum":["sensor","guard_attestation","mock_sensor"]},
        "passage_reference":{"type":"string","minLength":1,"maxLength":100},
        "notes":{"type":"string","minLength":10,"maxLength":500}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000005","event_type":"entry_confirmation","occurred_at":"2026-10-23T02:15:10Z","producer_id":"desktop-guard-01","correlation_id":"70000000-0000-4000-8000-000000000001","data":{"decision_id":"80000000-0000-4000-8000-000000000004","gate_id":"gate-north","lane_id":"lane-car-in","confirmed_at":"2026-10-23T02:15:10Z","confirmation_source":"guard_attestation","passage_reference":"home-run-001-entry","notes":"Witnessed simulated car crossing at the tabletop gate."}}
```

### 7.6 Exit confirmation — `exit_confirmation.schema.json`

**Producer:** trusted exit sensor or authorized guard. **Consumer:** backend passage/visit transaction service. **Trigger:** departure after current exit permission. **Workflow:** car plate exit and motorcycle RFID-only exit. Suggested POST: `/api/v1/passages/exits`.

Entry confirmation rules apply, plus required active `visit_id` matching the exit decision. Never close a visit by plate/RFID match alone or by passing an arbitrary visit UUID. Success atomically closes one visit and releases its assignment; repeated confirmation is harmless and returns the original result. New conflicting evidence returns `409`; no active visit decision uses domain `ACTIVE_VISIT_NOT_FOUND`. A valid release does not override an occupied camera state.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"exit_confirmation"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["decision_id","visit_id","gate_id","lane_id","confirmed_at","confirmation_source","passage_reference"],
      "properties":{
        "decision_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "visit_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "gate_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "lane_id":{"$ref":"common.schema.json#/$defs/stable_id"},
        "confirmed_at":{"$ref":"common.schema.json#/$defs/utc"},
        "confirmation_source":{"enum":["sensor","guard_attestation","mock_sensor"]},
        "passage_reference":{"type":"string","minLength":1,"maxLength":100},
        "notes":{"type":"string","minLength":10,"maxLength":500}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000006","event_type":"exit_confirmation","occurred_at":"2026-10-23T03:10:10Z","producer_id":"desktop-guard-01","correlation_id":"70000000-0000-4000-8000-000000000003","data":{"decision_id":"80000000-0000-4000-8000-000000000014","visit_id":"50000000-0000-4000-8000-000000000001","gate_id":"gate-north","lane_id":"lane-car-out","confirmed_at":"2026-10-23T03:10:10Z","confirmation_source":"guard_attestation","passage_reference":"home-run-001-exit","notes":"Witnessed simulated car departure after exit permission."}}
```

### 7.7 Parking assignment — `parking_assignment.schema.json`

**Producer:** backend allocation/visit service only. **Consumer:** mobile self view, guard desktop, backend notifications. **Trigger:** committed hold, passage activation, expiry/cancellation, or confirmed exit release. **Workflow:** building-based entry allocation and exit release. Suggested GET: `/api/v1/parking-assignments/{assignment_id}`; no direct client create/delete.

This isolated ranking example uses synthetic reference user/vehicle UUID suffix 901, outside the participant fixture. It does not assign a participant to CET or continue the participant sample chain. Actual participant-building mappings are unverified. All fields required. `assignment_id` identifies the resource; each change has a new `event_id` and increasing resource `version`. `held`: null visit/released time, future expiry. `assigned`: active visit, null expiry/released time. `released`: nonnull release time; visit may be null for an unused hold. Priorities/building come from DB and compatibility must pass. Output is sent only after commit. Consumers ignore older versions/refetch on gaps; reprocessing notification never reserves another space. Unauthorized reads are `403` or privacy-preserving `404` per approved access policy; clients must not infer other users' existence.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"parking_assignment"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["assignment_id","user_id","vehicle_id","visit_id","building_code","lot_code","space_id","space_code","status","created_at","expires_at","released_at","version"],
      "properties":{
        "assignment_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "user_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "vehicle_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "visit_id":{"$ref":"common.schema.json#/$defs/nullable_uuid"},
        "building_code":{"enum":["CET","REGISTRAR","STEERHUB","FITNESS CENTER","CEAFA","CICS","RGR"]},
        "lot_code":{"enum":["A","B","C","D"]},
        "space_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "space_code":{"type":"string","pattern":"^[ABCD]-[A-Z0-9-]{1,20}$"},
        "status":{"enum":["held","assigned","released"]},
        "created_at":{"$ref":"common.schema.json#/$defs/utc"},
        "expires_at":{"$ref":"common.schema.json#/$defs/nullable_utc"},
        "released_at":{"$ref":"common.schema.json#/$defs/nullable_utc"},
        "version":{"type":"integer","minimum":1}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000907","event_type":"parking_assignment","occurred_at":"2026-10-23T02:15:10Z","producer_id":"backend-main","correlation_id":"70000000-0000-4000-8000-000000000901","data":{"assignment_id":"40000000-0000-4000-8000-000000000901","user_id":"10000000-0000-4000-8000-000000000901","vehicle_id":"20000000-0000-4000-8000-000000000901","visit_id":"50000000-0000-4000-8000-000000000901","building_code":"CET","lot_code":"A","space_id":"30000000-0000-4000-8000-000000000001","space_code":"A-C01","status":"assigned","created_at":"2026-10-23T02:15:05Z","expires_at":null,"released_at":null,"version":2}}
```

### 7.8 Parking occupancy event — `occupancy_observation.schema.json`

**Producer:** authorized occupancy camera adapter. **Consumer:** backend physical-occupancy service. **Trigger:** stabilized state change or freshness refresh for a mapped space. **Workflow:** availability display/allocation/conflict detection; never gate authorization. Suggested POST: `/api/v1/observations/occupancy`.

All fields required. `correlation_id` MUST be null: an occupancy observation is not a gate session. `available|occupied|unknown` is physical state; confidence null for unavailable evidence/unknown. Calibration version and backend space/lot relation must match registration. Sequence numbers increase within a camera boot; store last accepted sequence **per space and boot** so reordered observations for another space are not wrongly discarded. Heartbeat establishes the active boot; previously closed boot IDs cannot be reactivated by delayed replay. Archive stale events without overwriting newer state and return an accepted receipt, with no allocation effect. Retry exact event content; do not emit a new UUID for a delivery retry. Unknown camera/space/scope is `403/422`; conflict creates a review/reconciliation, not an automatic release.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"occupancy_observation"},
    "correlation_id":{"type":"null"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["lot_code","space_id","physical_status","confidence","boot_id","sequence_number","calibration_version","model_version"],
      "properties":{
        "lot_code":{"enum":["A","B","C","D"]},
        "space_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "physical_status":{"enum":["available","occupied","unknown"]},
        "confidence":{"$ref":"common.schema.json#/$defs/nullable_confidence"},
        "boot_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "sequence_number":{"type":"integer","minimum":1,"maximum":9007199254740991},
        "calibration_version":{"type":"string","minLength":1,"maxLength":100},
        "model_version":{"type":"string","minLength":1,"maxLength":100}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000008","event_type":"occupancy_observation","occurred_at":"2026-10-23T02:15:15Z","producer_id":"occupancy-lot-a-01","correlation_id":null,"data":{"lot_code":"A","space_id":"30000000-0000-4000-8000-000000000001","physical_status":"occupied","confidence":0.94,"boot_id":"60000000-0000-4000-8000-000000000001","sequence_number":17,"calibration_version":"lot-a-polygons-1","model_version":"occupancy-demo-1"}}
```

### 7.9 Guard review — `guard_review.schema.json`

**Producer:** authenticated guard/admin using the desktop client. **Consumer:** backend review/decision service. **Trigger:** explicit approve/deny/escalate action on a displayed current exception. **Workflow:** human review and audit, followed by normal authorization/passage if eligible. Suggested POST: `/api/v1/guard-reviews`.

All fields required. `review_id` is client-created UUID; backend also deduplicates it. `actor_user_id` must equal the authenticated account; never trust it by itself. Require nonempty reason, target current `decision_id`, and `expected_attempt_version`. A stale action returns `409 STALE_VERSION`. Concurrent reviews lock the attempt; only the first valid action applies. Backend stores append-only reviewer/time/action/reason and decision linkage; escalation grants no permission.

Approval means request re-evaluation, never unconditional access. Approved scope is uncertainty after verified identity evidence or a resolved occupancy/configuration condition; re-run active user/vehicle/credential, authorization, capacity, expiry, duplicate-visit and lane checks. Obtain a fresh high-quality face/plate observation in the same still-valid attempt or document backend-approved guard identity attestation under a separately reviewed extension; **this minimum contract does not itself enroll/replace an identity**. Once review is required, the attempt remains in review while new evidence arrives; valid additional observations do not automatically bypass the pending guard action. At-home approval uses fresh valid observations resolving the uncertainty. Hard revoked/unknown credentials, verified identity mismatch, missing exit visit, and duplicate visits cannot be overridden through this normal endpoint. Their dashboard exceptions may be denied/escalated; remediation happens through approved administration/reconciliation and a new attempt. If the original attempt expires during review, create a new attempt rather than widening its deadline.

Success `201` stores the review with resulting attempt state/current decision in the standard response; an exact retry `200` returns it without another decision. No visit appears until separate passage confirmation.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"guard_review"},
    "correlation_id":{"$ref":"common.schema.json#/$defs/uuid"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["review_id","decision_id","actor_user_id","action","reason","expected_attempt_version"],
      "properties":{
        "review_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "decision_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "actor_user_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "action":{"enum":["approve","deny","escalate"]},
        "reason":{"type":"string","minLength":10,"maxLength":500},
        "expected_attempt_version":{"type":"integer","minimum":1}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000009","event_type":"guard_review","occurred_at":"2026-10-23T02:25:10Z","producer_id":"desktop-guard-01","correlation_id":"70000000-0000-4000-8000-000000000004","data":{"review_id":"41000000-0000-4000-8000-000000000001","decision_id":"80000000-0000-4000-8000-000000000015","actor_user_id":"10000000-0000-4000-8000-000000000101","action":"deny","reason":"Identity could not be verified during the supervised test.","expected_attempt_version":3}}
```

### 7.10 Device heartbeat — `device_heartbeat.schema.json`

**Producer:** registered ESP32/AI/camera adapter. **Consumer:** backend device health service. **Trigger:** boot and periodic heartbeat. **Workflow:** all device monitoring, clock/freshness safeguards. Suggested POST: `/api/v1/devices/heartbeats`.

All fields except `last_error_code` are required; correlation is null. `status` is self-reported and never overrides backend's derived offline state. Backend records `received_at`, validates UTC drift, tracks increasing boot/sequence state, and derives offline after threshold. `capabilities` must be a subset of registration; a heartbeat cannot add permissions. A new boot ID must be fresh/authenticated; already closed boot IDs remain closed. `last_error_code` is a safe code, not stack trace or credentials. The optional code is omitted when no error. `202/200` delivery; `401/403` requires provisioning repair. Repeated/out-of-order heartbeat must not make an old observation fresh. Expired sessions are not revived by reconnect.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"device_heartbeat"},
    "correlation_id":{"type":"null"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["status","boot_id","sequence_number","uptime_seconds","software_version","capabilities"],
      "properties":{
        "status":{"enum":["online","degraded"]},
        "boot_id":{"$ref":"common.schema.json#/$defs/uuid"},
        "sequence_number":{"type":"integer","minimum":1,"maximum":9007199254740991},
        "uptime_seconds":{"type":"integer","minimum":0,"maximum":9007199254740991},
        "software_version":{"type":"string","minLength":1,"maxLength":100},
        "capabilities":{"type":"array","uniqueItems":true,"items":{"enum":["rfid","plate","face","occupancy","passage","gate_controller"]}},
        "last_error_code":{"type":"string","pattern":"^[A-Z][A-Z0-9_]{0,63}$"}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000010","event_type":"device_heartbeat","occurred_at":"2026-10-23T02:20:00Z","producer_id":"rfid-entry-01","correlation_id":null,"data":{"status":"online","boot_id":"60000000-0000-4000-8000-000000000002","sequence_number":1,"uptime_seconds":0,"software_version":"rfid-demo-1","capabilities":["rfid"]}}
```

### 7.11 Realtime Flutter update — `realtime_update.schema.json`

**Producer:** backend post-commit notifier. **Consumer:** authorized mobile/desktop subscriber. **Trigger:** committed change to a subscribed resource. **Workflow:** dashboards, parking, history, review queue, device status. Suggested WSS: `/api/v1/ws/updates`.

All fields required. This minimum contract is an **invalidation notification**: clients fetch the authorized resource after receiving it; it is not a second source of domain records. `resource_id` is a UUID for all listed entity types except `device`, which uses the stable device ID. `resource_version` increases per resource. `stream_sequence` increases per authorized subscriber stream and is not a global activity count. Backend sends `refresh_required:true` and marks the first reconnect notification `resync_required:true`; app refreshes all subscribed snapshots on reconnect even if no notification arrives. Event/correlation IDs do not grant read permission. Student subscriptions never expose others' resource IDs or guard-only information.

Deduplicate event IDs, ignore older resource versions, and refetch on gaps/out-of-order delivery. WebSocket delivery is at least once/best effort with mandatory snapshot recovery, not exactly once. Log safe disconnect codes; unauthorized handshake is HTTP `401/403`, established session expiration closes with `1008`, graceful restart with `1012` where supported. Neither missing WS messages nor an offline cached allowed status may open a gate.

```json
{
  "$schema":"https://json-schema.org/draft/2020-12/schema",
  "allOf":[{"$ref":"common.schema.json"}],
  "properties":{
    "event_type":{"const":"realtime_update"},
    "data":{
      "type":"object","additionalProperties":false,
      "required":["resource_type","resource_id","resource_version","stream_sequence","refresh_required","resync_required"],
      "properties":{
        "resource_type":{"enum":["access_attempt","access_visit","parking_assignment","parking_space","guard_review","device"]},
        "resource_id":{"type":"string","minLength":1,"maxLength":64},
        "resource_version":{"type":"integer","minimum":1},
        "stream_sequence":{"type":"integer","minimum":1,"maximum":9007199254740991},
        "refresh_required":{"const":true},
        "resync_required":{"type":"boolean"}
      }
    }
  }
}
```

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000011","event_type":"realtime_update","occurred_at":"2026-10-23T02:15:10Z","producer_id":"backend-main","correlation_id":"70000000-0000-4000-8000-000000000001","data":{"resource_type":"parking_assignment","resource_id":"40000000-0000-4000-8000-000000000001","resource_version":2,"stream_sequence":42,"refresh_required":true,"resync_required":false}}
```

Minimum snapshot sources are attempt/visit/assignment GETs, availability, review queue, and devices in section 5. The approved contract must define field-level projections for these reads, including role-based redaction. Do not invent per-app WS payload formats.

## 8. Integration sequence and dependencies

The owner's backend/database work continues separately. Do not recreate migrations, seeds, authentication or Phase 4 operations from this guide. Start consumer modules with injected mocks, then integrate only the approved implemented interfaces. [Dated milestones](../DEVELOPER_HANDOFF/00_START_HERE.md#milestones) replace the historical relative-day schedule.

| Stage | Dependency | Required evidence |
|---|---|---|
| Independent development | Existing module paths, synthetic population and mock ports | Six consumer modules' clean setup/README, explicit mock startup and tests |
| Source/contract review | Sanitized registered routes, DTOs, relationships, owner approvals | Exact interface register and approved contract commit; no private import dataset |
| Shared mock integration | One candidate validator/fixtures and QA network mock when delivered | T01–T32 results, U007 separate cars/visits, role/refusal/expiry tests |
| Initial backend integration | Implemented interfaces plus SEC-01/SEC-02 and scoped test access | Real adapter receipts/projections; four workflows with independent passage, synthetic data |
| Hardware/camera integration | Registered devices, TLS, calibrated camera map and approved passage source | Separate physical evidence; no false completion from mocked hardware |
| Participant use | Consent/privacy/security/import/enrollment approval for each purpose | Owner-controlled evidence without private content in shared handoff |
| Demonstration | Full test/limitation report, security/privacy verification and owner operational readiness | Signed scope/release manifest and supervisor acceptance by target Dec 1–7 |

No real adapter is available merely because its proposed method appears in section 5. Manual selection of mock mode keeps development independent; it is never a fallback authorization service after real networking fails. Mark every unavailable link BLOCKED with owner/date in the central blocker register.

For failure/rollback, disable new automatic actions and preserve safe evidence, then defer to the owner's existing approved operations/recovery procedures. Do not invent or execute Phase 4 recovery approval, destructive DB reset, live restore or uncontrolled gate testing from this handoff.

## 9. Review, CI, contracts, and release governance

### 9.1 CODEOWNERS template

The following is a template for `.github/CODEOWNERS`; replace `@campus/...` with real repository teams at the initial checkpoint. No Git repository or configured branch/CI protection exists in this supplied copy. GitHub uses the last matching pattern, so specific documentation paths follow the general rule. This is one accountable owner per path, consistent with the blueprint. See [GitHub's CODEOWNERS rules](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners).

```text
*                                                        @campus/integration-lead
/contracts/                                              @campus/contract-steward
/backend/                                                @campus/backend-database
/database/                                               @campus/backend-database
/ai_services/plate_recognition/                           @campus/plate
/ai_services/face_recognition/                            @campus/face
/ai_services/parking_occupancy/                           @campus/occupancy
/apps/mobile/                                            @campus/mobile
/apps/desktop/                                           @campus/desktop
/hardware/esp32_rfid/                                     @campus/hardware
/integration/                                            @campus/qa-coordinator
/deployment/                                             @campus/devops-coordinator
/scripts/                                                @campus/devops-coordinator
/.github/workflows/                                      @campus/devops-coordinator
/docs/                                                   @campus/integration-lead
/docs/privacy/                                           @campus/privacy-custodian
/docs/PLATE_RECOGNITION_DEVELOPMENT.md                     @campus/plate
/docs/FACE_RECOGNITION_DEVELOPMENT.md                      @campus/face
/docs/PARKING_OCCUPANCY_DEVELOPMENT.md                     @campus/occupancy
/docs/BACKEND_DATABASE_DEVELOPMENT.md                     @campus/backend-database
/docs/MOBILE_APP_DEVELOPMENT.md                           @campus/mobile
/docs/DESKTOP_APP_DEVELOPMENT.md                          @campus/desktop
/docs/ESP32_RFID_DEVELOPMENT.md                           @campus/hardware
```

A CODEOWNERS match is not proof of approval from every affected team. Enforce affected-team approvals with repository rules/check automation where available; otherwise the integration lead checks a required PR approval matrix before merge. Contract steward approval plus backend and affected producer/consumer approvals are mandatory regardless of the pattern above. Protect changes to CODEOWNERS/branch rules themselves with integration-lead review.

### 9.2 Required checks

Every PR runs relevant formatting/lint/type or static checks, unit tests, contract validation, example validation, secrets/private-artifact checks, and a path/ownership/handoff check. Backend/schema PRs run migrate-from-empty and upgrade-from-last-tag, repeatable seeds, real PostgreSQL integrity/concurrency tests, and provider tests. Flutter PRs run formatting, analysis, unit/widget/contract tests; Windows build checks require a Windows runner. AI PRs run CPU synthetic/small safe fixtures and backend-adapter tests without downloading private datasets; model evaluations run in a controlled environment with sanitized evidence. Firmware PRs compile the chosen board profile and test event/retry logic, with bench evidence for hardware behavior. Cross-module changes run the affected scenarios. Run the full mock integration suite nightly or at least every integration checkpoint.

PR description records problem/behavior, affected paths/contracts, schema/migration effect, validation commands/results, known limitations, and issue/evidence links. Reviewers check failure paths and privacy as well as success screenshots. New failure or a material implementation change justifies rerunning affected checks; do not claim checks that were not executed.

### 9.3 Release manifest and handoff evidence

For each integration tag create `docs/releases/<tag>.md` with: commit hashes for the single repo and any external artifacts, contract version/approval commit, DB migration head, seed fixture version, Python/Flutter/Dart/PostgreSQL/firmware versions, model/checksum/calibration versions, enabled mock/physical components, environment profile, test run/evidence links, open limitations, owners, and sign-off date. A release must be reproducible from this manifest. Dataset content and secrets are referenced through protected storage identifiers, never copied into the manifest.

## 10. Environments, toolchains, and operational runbook

### 10.1 Historical toolchain proposals — not verified current pins

The table below is intentionally retained as the **2026-10-23 historical proposal**, not a current toolchain/version compatibility statement. The sibling backend manifest/lock is inspectable (CPython >=3.12,<3.13 declared); its status records report PostgreSQL 17.11. AI/Flutter/firmware dependency files remain placeholders and their proposed SDK pair/builds are unverified. These observations do not establish a running environment. Use the owner's tested locks and record a clean build before adopting any version; no check has been executed by this documentation delivery. Do not infer security support, latest releases or approval from these historical numbers.

| Tool | Historical suggested target / future pinning requirement | Verification |
|---|---|---|
| Backend Python | CPython 3.12.x; exact security patch/distribution pinned in build image and manifest | `python --version`; FastAPI/SQLAlchemy/Pydantic locks tested together |
| AI Python | CPython 3.12.x default; 3.11.x allowed only as a documented per-service wheel/GPU compatibility exception | Separate `.venv`; exact runtime, OS, CPU/CUDA and wheels recorded |
| Flutter / Dart | Proposed Flutter 3.35.7 stable with its bundled Dart 3.9.2; both apps use the same approved pair | `flutter --version`, `flutter doctor -v`; pin SDK/commit, do not install unrelated Dart |
| PostgreSQL | 16.x; exact supported patch and container digest frozen per integration release | `SELECT version()`; test on PostgreSQL, not SQLite |
| Python backend packages | FastAPI, SQLAlchemy 2.x, Alembic, Pydantic 2.x, psycopg, pytest | Exact versions in backend lock, approved OpenAPI output verified |
| Arduino ESP32 | Arduino core 3.3.0 candidate baseline; patch upgrades reviewed and regression-tested | Board/core manifest; pin RC522 library and board FQBN |
| ESP32 build tools | Arduino CLI 1.x with exact tested patch + `sketch.yaml`; optional Arduino IDE 2.x using same core | `arduino-cli version`, compile output; record final pins by Day 5 |
| Optional PlatformIO | PlatformIO Core 6.x only if hardware team demonstrates/pins compatible framework/core | Do not assume default platform resolves to the Arduino baseline |
| Container tooling | Docker Engine/Desktop with Compose v2 | `docker compose version`; no floating release image tags |
| Android / Windows builds | Android SDK/JDK/Gradle from the approved Flutter build; Windows 10/11 x64 + Visual Studio C++ desktop build tools | Capture `flutter doctor -v`, SDK/Gradle lock/build evidence |

Review security updates before locking release patches; do not freeze an obsolete patch merely because it appears in an example. For official release/tool information, use the [Flutter SDK archive](https://docs.flutter.dev/install/archive), [Python supported version status](https://devguide.python.org/versions/), [PostgreSQL version policy](https://www.postgresql.org/support/versioning/), [ESP32 core release](https://github.com/espressif/arduino-esp32/releases/tag/3.3.0), and [Arduino CLI installation documentation](https://docs.arduino.cc/arduino-cli/installation/). Verify the actual Dart pairing from the downloaded Flutter SDK. OpenAPI 3.1.1 and JSON Schema 2020-12 are the proposed contract dialects; OpenAPI 3.1 supports that JSON Schema vocabulary. See the [OpenAPI 3.1.1 specification](https://spec.openapis.org/oas/v3.1.1.html).

### 10.2 Configuration and execution boundary

Local/mock, controlled test and production-like demonstration profiles remain separate. Only local synthetic mock work is ready from this package. The sibling has implementation paths, scaffold/bootstrap tooling and a usable backend manifest, but no runnable mock server or consumer behavior. Module package/SDK/board prerequisites must be completed. Application/device auth is absent; actual health handlers are limited monitoring and not business readiness.

Each module guide supplies safe consumer configuration and standard SDK setup examples, with future entry points explicitly labeled delivery targets. Per-service Python locks, app pubspec locks and tested board/tool profiles must be delivered by their owners. Inject mock transports/repositories/streams now; real configuration requires source/contract/security/privacy review.

Only backend receives database configuration. Consumers receive public API origins and individually scoped runtime credentials only after approval. Secrets remain empty in tracked templates. Flutter compile-time defines are public; session tokens use secure storage. Camera stream URLs and Wi-Fi/device secrets are privately provisioned. Never enable a gated API or skip TLS to satisfy a demo.

No backend startup, migration, seeding, participant import, recovery or deployment command was executed or authorized by this QA review. Follow the owner's current implementation README/runbooks when supplied; do not run the historical backend brief as instructions. Existing Phase 4 restrictions remain in force. This task executes documentation checks only.

## 11. Required at-home integration testing

The maintained [test register and submission procedure](../DEVELOPER_HANDOFF/04_TESTING_AND_SUBMISSION.md) is the single scenario source. It preserves T01–T20 meanings and extends to T21–T32, with expected results, producer/consumer, contract ID, test owner and evidence requirements. This replaces obsolete fixtures that assigned participant buildings or used the old population.

Use **7 participants, 8 vehicles, 5 cars and 3 motorcycles**, with the exact [synthetic UUID/code/credential mapping](../DEVELOPER_HANDOFF/01_SYSTEM_OVERVIEW.md). U007/V007 and U007/V008 share a user but keep separate vehicle identities and sequential visits. No participant-building mapping is supplied; ranking tests use independent synthetic reference cases. Shared-vehicle authorizations use explicit temporary synthetic links, not an altered official dataset.

Current independent tests use in-process mocks/fake clock/capture/streams and an independent mock passage source. The shared network runner and business handlers are not implemented in the inspected sibling source; no backend process, database or hardware was used in this review. Source-verified authenticated provider tests, PostgreSQL concurrency tests, physical camera/reader tests and supported real WS reconnection are future gated work owned by their teams. Actual participant/biometric/recovery/device operations are not authorized by this handoff.

Capture sanitized versions, commands, inputs/outputs, safe IDs, before/after state and effect counts. PASS requires assertions; FAIL has owner/issue. NOT RUN/BLOCKED never counts as passing, and mock accuracy does not establish physical model/device performance. No private media, credentials, consent forms or actual plates/UIDs in evidence.

## 12. Mandatory team integration checklists

Each team attaches a completed copy to its handoff PR. Every box requires a link, command/result, or named reviewer, not only a tick. Shared review/sign-off must be completed for any changed contract or workflow.

### 12.1 Common checklist — required for all seven teams

- [ ] Assigned folder names/paths match [Master Project Structure](MASTER_PROJECT_STRUCTURE.md), with no extra repository or duplicate authority.
- [ ] Team lead, responsible developers, backup, and CODEOWNERS assignment are recorded.
- [ ] Clean dependency installation succeeds from committed manifest/lock; runtime/toolchain versions are recorded.
- [ ] Configuration templates are complete; local/test/demo setup and required variables are documented; real secrets are excluded.
- [ ] Approved OpenAPI/schema commit and contract version are recorded; all emitted/consumed examples validate.
- [ ] UUIDs/stable producer IDs/correlation IDs are used correctly; U001/V001 are display-only.
- [ ] UTC timestamps include `Z`; producer/server times are distinct; Flutter local display uses Asia/Manila.
- [ ] Errors/reason codes/statuses follow the common catalog; no string matching on display messages.
- [ ] Unit tests pass for meaningful module behavior, including invalid/missing inputs.
- [ ] Mock API/client tests pass without cameras, real models, or unrelated dependencies.
- [ ] Contract and relevant real-backend integration tests pass, with accepted event/response IDs.
- [ ] Network timeout/retry/disconnection/duplicate/stale-event cases are demonstrated and logged visibly.
- [ ] Access control, secret scanning, private artifact exclusion, and privacy handling are reviewed.
- [ ] Logs are structured/redacted and include correlation/event/request IDs where available.
- [ ] Source, README, setup/start/stop commands, test commands, canonical development guide, and limitations are delivered.
- [ ] At-home evidence identifies fixture, environment, mock/physical scope, timestamp, and commit.
- [ ] Required owner/shared contract reviews pass; cross-team changes were coordinated.
- [ ] Acceptance is signed by module owner, consuming/producing counterpart lead, QA coordinator, and integration lead for the release.

### 12.2 Team-specific sign-off

| Team | Additional mandatory checks | Acceptance reviewers |
|---|---|---|
| Plate AI | Saved/webcam/video inference; normalized plate/confidence/model policy; unknown/unreadable; entry/exit direction; backend retry; no local authorization; held-out OCR/detection evidence | Plate lead + backend lead + QA |
| Face AI | Consented UUID mapping/import; no names/buildings predicted; no-face/multiple-face/unknown/mismatch; exact task trigger/correlation; template/model compatibility; protected images/embeddings; false-accept/false-reject evidence | Face lead + backend lead + privacy custodian + QA |
| Occupancy AI | Approved space mapping/polygons; car/motorcycle handling; smoothed available/occupied/unknown; per-space sequence/boot and stale recovery; no allocation changes; conflict tabletop and camera evidence | Occupancy lead + backend lead + QA |
| Backend/database | Current owner-verified schema inventory (27 static source declarations; historical 19-entity proposal is not the current inventory); single migrations; protected participant process and separate synthetic 7-user/8-vehicle fixtures; many-to-many tests; role/ownership checks; state/passage separation; atomic holds/visits/releases; uniqueness/concurrency/outbox; backups/restore/deletion ledger | Backend lead + contract steward + DevOps + QA |
| Flutter mobile | All seven required screens including multiple registered vehicles; mock/real data switch; own profile/history/assignment only; no registration/enrollment/approval screens; secure session storage; offline/empty/error states and authoritative WS recovery | Mobile lead + backend lead + QA |
| Flutter desktop | All eight required screens; guard/admin roles; current review versions/reasons; monitored recognition vs permission vs passage; independent physical/allocation state; secure evidence viewing; offline/reconnect | Desktop lead + backend lead + QA |
| ESP32 RFID | Documented wiring/core/board/libs; Wi-Fi+TLS/device auth; both configured directions; pending face on entry; RFID-only exit; debounce+same-ID retry; heartbeat/offline; expiry+reboot+single actuation; no opening on failure | Hardware lead + backend lead + DevOps + QA |

If one team cannot complete a check, record issue, owner, risk, workaround, and retest date. The integration lead may scope a demo to explicitly simulated hardware, but cannot waive no-offline-opening, identity/authorization checks, privacy, DB integrity, or truthful evidence requirements.

## 13. Dated milestones to December 2026

Target demonstration: **December 1–7, 2026**, not guaranteed. The single [milestone table in start here](../DEVELOPER_HANDOFF/00_START_HERE.md#milestones) sets Oct 30–Nov 5 independent setup/mock ports and sanitized source review, Nov 6–12 mock integration/contract agreement, Nov 13–19 initial approved backend integration, Nov 20–24 cameras/hardware/security/privacy verification, Nov 25–30 full tests/fixes, then Dec 1–7 final rehearsal/demonstration.

Independent inference/UI/retry work does not wait for backend completion. Every real link depends on exact implemented DTOs/routes, approved contracts, authentication/device scopes and security/privacy gates; participant use additionally requires specific consent/enrollment/import authorization. Keep missed dependencies visible with named owners and dates. Declare simulated scope explicitly or revise schedule; do not invent approvals or weaken invariants to meet a date. Existing Phase 4 operations readiness is supplied by its owner without modifying/testing recovery here.

## 14. Final integration acceptance criteria and sign-off

Integration-ready means all criteria below pass for the declared release scope. Mandatory security/data invariants cannot be waived. A campus demonstration also needs supervisor acceptance of hardware/model limitations, actual connectivity, manual procedures, and consented participant data handling.

| # | Acceptance requirement | Minimum objective evidence |
|---|---|---|
| 1 | All services start with documented commands from a clean checkout | Setup/startup logs per module, exact runtime/commit, readiness and device health; no missing private configuration keys |
| 2 | Database migrations and seed scripts succeed and are repeatable | Empty DB + previous-release upgrade, same migration head, four lots/seven building priority rows/28 ranks and the synthetic 7-participant/8-vehicle mapping; owner's actual schema/import evidence supplied separately, no duplicates on repeat |
| 3 | AI modules submit contract-compliant observations | Schema/provider/consumer tests and accepted real-adapter event receipts for plate/face/occupancy; models and policy versions recorded |
| 4 | RFID reaches FastAPI reliably under normal connectivity | Three motorcycle credential cases on actual reader where declared physical; proposed gate: 20 scans per configured direction, 100% delivery within 5 seconds on stable test LAN, no duplicate effects; longer delays/failures are investigated and retested |
| 5 | Backend validates active users, credentials, vehicles and many-to-many links correctly | T01–T08, hard-denial override rejection, multiple-user/car authorization tests, no association reassignment |
| 6 | Prioritization matches all seven PostgreSQL configurations | Parameterized first/fallback choice tests, exact 28 ranking rows, changed test DB ranking reflected without client code changes |
| 7 | Allocation respects compatibility, capacity and concurrency | T09/T10/T12/T16; exactly one live hold/assignment per space/vehicle; 20 repeated real-DB competing-request runs; stale/unknown excluded |
| 8 | Mobile displays authenticated user's information | Seven screens including U007's two registered cars against the approved implemented backend, T18/T19 and self-profile/history/assignment proof, no other student's data |
| 9 | Desktop displays recognition, review, parking, and devices | Eight screens with actual API/WS state, T12/T13/T17/T18, role-scoped audit/review actions |
| 10 | Entry/exit visits remain consistent with physical passage and assignments | T01/T04/T07/T08/T20; no visit before passage, no early exit release; idempotency/expiry/transaction rollback evidence |
| 11 | All major workflows pass required at-home tests | T01–T32 plus mandatory cross-cutting cases, exact release hash/environment/mock vs physical scope, no hidden skipped failures |
| 12 | Network/backend failures never grant unauthorized access | T13/T14/T15/T18, controller reboot/expired-decision tests, one-time actuation, zero offline approvals |
| 13 | No private biometric images, credentials, or unnecessary personal data are exposed in repository | Secrets/artifact/history review, protected dataset/consent records, approved retention, deletion and restore-ledger rehearsal |

Recognition performance acceptance is calibrated by each AI team on held-out consented/synthetic data and approved before demo; do not invent accuracy percentages from seven potential participants or treat successful mocks as evidence of model accuracy. Record false accepts/rejects, lighting/camera conditions, processing/transport latency, and unsupported cases. Unvalidated face liveness or UID cloning resistance must be stated as limitations of the supervised prototype.

Sign-off record in `docs/releases/<tag>.md`:

```text
Release tag / repository commit:
Contract version / approval commit:
Database migration head / seed version:
Environment / tested component scope (mock or physical):
T01–T32 report and supplemental test links:
Model / calibration / firmware / runtime versions:
Known limitations and approved demonstration scope:
Backup checksum / restore rehearsal / rollback owner:
Privacy review / deletion contact / retention deadline:
Plate / face / occupancy lead approvals:
Backend-database / mobile / desktop / hardware lead approvals:
Contract steward / QA / DevOps / privacy custodian approvals:
Integration lead approval / date:
Supervisor demonstration approval / date:
```

An unsigned or partially tested release remains an integration candidate. Students may continue independent development, but must not describe it as integration-ready or enable uncontrolled automatic access.
