# SENTRY parking occupancy development guide

Updated 2026-10-30. Owner: occupancy team. Prototype: **7 participants, 8 vehicles, 5 cars, 3 motorcycles**; U007 has V007 and V008. Monitor lots **A, B, C and D** with cameras. The module estimates physical occupancy; FastAPI owns official history, conflict handling and parking assignments. No direct reservation, release, gate permission or PostgreSQL access.

Read [start here](../DEVELOPER_HANDOFF/00_START_HERE.md), [contract register](../DEVELOPER_HANDOFF/02_INTEGRATION_CONTRACTS.md), [population](../DEVELOPER_HANDOFF/01_SYSTEM_OVERVIEW.md), [workflows](../DEVELOPER_HANDOFF/05_INTEGRATION_WORKFLOWS.md). QA inspected the sibling occupancy scaffold and backend: package/locks/config loading are placeholders, its entry point deliberately raises RuntimeError and occupancy/read/WS handlers do not exist. Wire examples are **PROVISIONAL CANDIDATE-2026-10-30.2**, not implemented interfaces.

## Final QA integration boundary

**READY_FOR_MOCK_DEVELOPMENT** means ready to implement against synthetic ports, not a delivered running module. **READY_FOR_REAL_API_INTEGRATION: no. BLOCKED_PENDING_CONTRACT_VERIFICATION** applies to real business adapters. Target: **December 1–7, 2026**, subject to the shared milestones and approvals.

The current two-type requirement is verified against sibling docs/PARKING_COMPATIBILITY_REQUIREMENTS.md; its legacy database CHECK still permits mixed, a tracked gap rather than current consumer policy. Use configured compatibility, never infer it from X/C/M code suffixes. Actual occupancy/availability/history/WS handlers are absent; observations and assignment conflict handling remain mock targets, not working backend services.

SEC-01 is runtime database least-privilege work and SEC-02 is database-function/search-path hardening, both still OPEN in inspected evidence. Application authentication/device identity and the privacy bridge require their own approved implementation; none is supplied by those finding IDs. Do not bypass them or change Phase 4 controls.

## Technology and planned files

Use Python, OpenCV, a YOLO vehicle detector and configurable polygon geometry. Detect cars and motorcycles; represent physical state as `available|occupied|unknown`. Unknown includes insufficient evidence, occlusion, stale/disconnected camera and incompatible calibration. Use only `car_only|motorcycle_only` compatibility from backend configuration. The current owner-approved exclusive policy supersedes old mixed-space examples. ORM/migrations still allow legacy `mixed`; report that schema gap without creating a mixed category or changing the database.

```text
ai_services/parking_occupancy/
  README.md
  pyproject.toml
  requirements.lock
  .env.example
  src/parking_occupancy/
    __init__.py
    __main__.py
    capture.py
    inference.py
    geometry.py
    smoothing.py
    freshness.py
    events.py
    backend_client.py
  configs/cameras/example.yaml
  configs/polygons/example.json
  datasets/{raw,processed,evaluation}/
  models/{README.md,manifest.example.json}
  scripts/{mark_polygons.py,evaluate.py}
  tests/{unit,contract,integration,fixtures}/
  outputs/
```

| File | Responsibility |
|---|---|
| `capture.py`, `inference.py` | Camera/video/frame acquisition and car/motorcycle detections with model metadata |
| `geometry.py`, `mark_polygons.py` | Polygon authoring/validation, resolution transform, overlap association; reject degenerate polygons |
| `smoothing.py` | Configurable consecutive-frame/hysteresis confirmation, state confidence and explicit uncertainty |
| `freshness.py` | Disconnect/stale transitions, boot UUID and monotonic sequences; never infer empty from missing frames |
| `events.py` | Candidate occupancy/heartbeat payload validation and change/freshness emission |
| `backend_client.py` | Injected mock/real observation port, scoped camera/space identity, receipt/retry queue; no assignment writes |
| `__main__.py`, configs | Startup/config/DI; safe camera and polygon examples; no private stream URL |
| `evaluate.py`, tests/README/manifests | Held-out occupancy evaluation, geometry/state/mock tests, exact commands/versions/licenses and limitations |

No physical layout/capacity/campus camera mapping is verified here. Example polygons/space UUIDs are synthetic only; obtain the registered backend space map/calibration before real transport.

## Setup and environment

Replace non-installable pyproject/lock placeholders, blocking entry point and empty tests with reviewed dependencies, behavior and synthetic mocks first. Then use these standard commands from the implementation module (not executed here):

```powershell
python --version
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.lock
.\.venv\Scripts\python.exe -m pip install --no-deps -e .
.\.venv\Scripts\python.exe -m pytest tests
```

Required future CLI, not currently runnable:

```powershell
.\.venv\Scripts\python.exe -m parking_occupancy --config configs/cameras/example.yaml --backend-mode mock
```

Deliver still/folder/video/webcam modes and `--help`; no plate/face dependencies needed. Candidate safe `.env.example`:

```dotenv
BACKEND_MODE=mock
BACKEND_API_BASE_URL=
DEVICE_ID=occupancy-lot-a-01
DEVICE_TOKEN=
TLS_CA_FILE=
CAMERA_SOURCE=
LOT_CODE=A
POLYGON_CONFIG=configs/polygons/example.json
MODEL_PATH=
MODEL_VERSION=occupancy-demo-1
CALIBRATION_VERSION=lot-a-polygons-1
PRIVATE_ARTIFACT_ROOT=
```

Configure smoothing/freshness/heartbeat intervals in versioned safe config. Old 30-second freshness is a proposed test default, not current backend behavior. Private overrides contain credentials; protected outputs/media stay outside Git. No database URL.

## Implementation phases

**Objective:** Deliver fresh per-space physical occupancy for A–D, keeping allocation and official history backend-owned.

Follow the phases in order and add meaningful tests plus module README/runbook updates in each phase. Source paths below are relative to `ai_services/parking_occupancy/`; abbreviated Python filenames live under its existing `src/parking_occupancy` package where applicable. Preserve existing imports, feature folders and working code; these are delivery targets, not claims of current implementation. Edit only the assigned module. Backend/database, other teams' files, shared contracts and Phase 4 controls remain owner-controlled. Required tools, full tree and file responsibilities are specified above; use existing tested locks rather than inventing version pins.

| Phase | Ordered implementation work | Expected source files | Output / deliverable | Phase acceptance and tests |
|---|---|---|---|---|
| 1. Environment and camera setup | Inspect scaffolds; resolve a separate CPU Python/OpenCV/YOLO environment, safe capture aliases and model licenses/checksums. Generate empty/full/occluded synthetic scenes; do not connect private campus streams. | `pyproject.toml; requirements.lock; capture.py; configs/cameras/example.yaml` | Installable service, injected capture/detector/clock and mock startup. | Clean setup/config tests, missing-weight failure and no-frame handling with no GPU/network requirement. |
| 2. Parking-space configuration | Model synthetic space UUIDs/lots A–D and exclusive car_only/motorcycle_only compatibility. Validate identity/config version and preserve backend building priority; no inferred suffix types, capacities or participant buildings. | `configs/polygons/example.json; geometry.py` | Validated synthetic space/camera registry. | Duplicate/unknown IDs, wrong lot/type and mixed-space configuration rejected; official mappings remain a real-integration prerequisite. |
| 3. Polygon annotation | Implement authoring/import and polygon validation against reference resolution/calibration. Define boundary/overhang/overlap ambiguity and controlled resolution transforms; reject moved-camera calibration. | `scripts/mark_polygons.py; geometry.py` | Reproducible synthetic polygon map and preview. | Degenerate/out-of-bounds polygons, scaling, intersections, double counting and camera-resolution mismatch tests. |
| 4. Vehicle detection | Implement injectable YOLO car/motorcycle detections with CPU inference and model metadata. Evaluate scale/angle/occlusion classes without treating absence of boxes as proof of an empty space. | `inference.py; models/manifest.example.json` | Detector adapter and documented baseline failures. | Synthetic detector-double class/box tests; optional licensed-weight smoke run; unavailable detector makes coverage unknown. |
| 5. Occupancy classification | Associate detections with polygons and output available/occupied/unknown plus confidence. Keep compatibility independent from physical status and avoid inferring user/vehicle identity from a box. | `geometry.py; inference.py; events.py` | Per-space physical classification for empty/partial/full layouts. | Overlap/partial/occluded/wrong-class scenes, nullable unknown confidence and no occupant-identity leakage. |
| 6. Temporal smoothing | Implement configurable consecutive evidence/hysteresis and change emission; distinguish stable transitions from jitter and bound history/buffers. | `smoothing.py; configs/cameras/example.yaml` | Stable per-space transitions with policy version. | Alternating detections, occupied→available delay, frame drops and timeout; missing data cannot settle to available. |
| 7. Unknown/stale and recovery | Implement fake-clock freshness, camera degraded state, boot UUID and per-space monotonic sequence. Mark disconnected/moved/uncalibrated coverage unknown; fresh frames, not heartbeat or old replay, restore coverage. | `freshness.py; capture.py` | Reproducible stale/reconnect state timeline. | Clock advancement, old boot/out-of-order sequence, reconnect and heartbeat-only tests; active visit/allocation not released on unknown. |
| 8. Backend events and mocks | Serialize OCCUPANCY/HEARTBEAT with correlation_id:null using the existing schemas. Inject mock sink and bounded retry queue; preserve original event/body/time, emit changes plus fresh periodic observations. | `events.py; backend_client.py; tests/contract/` | Runnable in-process sink, receipts and protected retry counters. | 202/200 replay, 409 changed content, scope mismatch, outage/queue saturation and exact UTC/sequence preservation. |
| 9. Evaluation | Freeze detector/calibration/policy and session splits; evaluate each physical state, false available rate, unknown fraction and transition/freshness latency; report synthetic limitations and hardware. | `scripts/evaluate.py; tests/fixtures/` | Per-state confusion/latency report with denominators. | Repeatable empty/full/occluded A–D scenes and no final-test tuning; toy performance not described as campus accuracy. |
| 10. Real-time integration and handoff | Mock occupancy→backend reconciliation→authorized app snapshots; show physical state vs held/assigned separately. Require approved space mappings, source DTOs, scoped auth/TLS, producer ordering and implemented reads/WS before real mode. | `backend_client.py; tests/integration/; README.md` | Mock conflict/reconnect demo, gated adapter and complete handoff. | T09–T16/T18/T31: occupied-vs-held conflict, no reallocation after possible action, release does not force physical available; real/provider checks remain BLOCKED. |

For actual FastAPI integration, use the exact status/DTOs in the shared register and the [workflow acceptance matrix](../DEVELOPER_HANDOFF/05_INTEGRATION_WORKFLOWS.md#workflow-acceptance-matrix). Approved source/contracts, authentication/privacy/device scopes, TLS/time, provider/consumer tests and applicable security/operations clearance must precede connection. In-process mocks implement these port behaviors locally with synthetic principals, fake clock and configurable failures; no new backend server or live endpoint is required. Contract review requests go to the steward/backend owner; do not edit canonical schemas yourself.

## Input/output and candidate payload

Input: timestamped frame, camera registration, model and calibrated polygons. Output: per-space physical state/confidence, lot/space identity, observation time, boot/sequence and model/calibration versions. It does not identify who parked there; occupied at an assigned space is usually expected, not proof of a driver mismatch.

Candidate OCCUPANCY operation is proposed `POST /api/v1/observations/occupancy`, not verified implemented. Fields are defined in [shared §7.8](DEVELOPER_RULES_AND_INTEGRATION.md#78-parking-occupancy-event--occupancy_observationschemajson). All fields required; correlation is **null**:

```json
{"schema_version":"1.0.0","event_id":"80000000-0000-4000-8000-000000000028","event_type":"occupancy_observation","occurred_at":"2026-10-30T02:15:15Z","producer_id":"occupancy-lot-a-01","correlation_id":null,"data":{"lot_code":"A","space_id":"30000000-0000-4000-8000-000000000001","physical_status":"occupied","confidence":0.94,"boot_id":"60000000-0000-4000-8000-000000000001","sequence_number":17,"calibration_version":"lot-a-polygons-1","model_version":"occupancy-demo-1"}}
```

For missing evidence use `physical_status:"unknown",confidence:null` in a distinct new observation. Same event retry preserves all fields. Candidate response is common envelope with Receipt, first `202`, exact replay `200`; scope/structure errors `403/422`, changed-ID-content conflict `409`. Ordering/freshness decisions belong to backend; archive-only late observations never overwrite current physical state. Heartbeat cannot refresh the timestamp of an old space observation.

Backend compares physical state against held/assigned state and reports conflict. It cannot identify an occupant from occupancy alone. In-flight/possibly actuated entry must not have its space silently reassigned. Releasing an assignment never sets physical state available. U007's two registered cars cannot produce two assignments merely because two vehicles are registered; source indexes permit only one active registered visit and one live assignment per user, as well as per vehicle. No admission handler enforces a live workflow yet.

## Tests and at-home procedure

Unit tests: polygon validity/resizing/overlap, class mapping, smoothing/hysteresis, no-evidence unknown, fake-clock freshness, boot and per-space sequences. Mock contract tests: fields/nullable confidence, scope mismatch, unavailable backend, same-ID retry, old boot/out-of-order sequence and capacity state separation. Shared cases T09–T16/T18/T31 apply.

1. Mark a synthetic/tabletop layout with separate car-only and motorcycle-only spaces, including wrong-type negative cases; record camera resolution/calibration.
2. Replay empty and occupied stills; inspect state/confidence per polygon, not only drawn boxes.
3. Move a vehicle into/out of each region; verify smoothed transition and detection delay.
4. Obstruct a region/change lighting; verify unknown/uncertain rather than assumed empty.
5. Fill every configured space in each of A–D; mock availability reaches full and backend cannot allocate incompatible/unknown/held spaces.
6. Stop capture and advance fake clock beyond freshness; all affected coverage becomes effectively unknown. Disconnect/reconnect tests use new authenticated boot metadata as needed and fresh frames, never replay to mark fresh.
7. Deliver a new sequence then delayed older/old-boot observations; current state must not regress.
8. Inject occupied evidence during a hold; backend mock produces conflict/review. For an active visit, unknown/contradictory state retains visit/assignment for reconciliation.
9. Close a simulated visit with physical occupied unchanged; only later fresh available evidence changes physical state.
10. Disconnect mock transport, verify visible bounded queue/backoff and exact replay after reconnect; no AI reservation/release calls.

Report per-state confusion matrix/precision/recall, per-space accuracy, false available/occupied rate, unknown proportion, transition p50/p95 delay, stale detection time, reconnection time and processing/transport latency, with counts and tested conditions. Agree thresholds before final evaluation; miniature/synthetic metrics do not establish campus performance.

## Troubleshooting and acceptance

Frequent flicker: inspect detector/geometry and calibrate hysteresis on held-out transitions. All spaces empty despite visible vehicles: check frame dimensions, polygon transform, classes and confidence; mark unknown until resolved. Reconnect reverts state: inspect boot/sequence and distinguish heartbeat time from observation time. UI differs from AI: compare physical versus allocation/freshness and resource versions, not a single “available” flag. Refused API: inspect contract/scope/gate evidence with owner; never bypass to database.

- [ ] Lots A–D and exclusive car-only/motorcycle-only compatibility tested without changing priority policy or inventing participant-building mappings.
- [ ] Available/occupied/unknown, temporal smoothing, stale/disconnect/reconnection and history ordering demonstrated.
- [ ] Conflict reporting preserves backend assignment/visit authority; AI never reserves/releases.
- [ ] Required files/setup/CLI/config, safe synthetic fixtures, unit/mock tests and held-out/calibration reports delivered.
- [ ] No private camera/media/credentials in package; approved real adapters remain blocked until verified.

Submit a module PR under [shared submission rules](../DEVELOPER_HANDOFF/04_TESTING_AND_SUBMISSION.md) with versions, commands/results, calibration/model manifests, synthetic payloads, sanitized evidence, limitations and owner/backup. Occupancy/backend/QA/integration reviewers approve affected scope; physical data/camera use also needs its separate privacy/operations approval.
