# SENTRY testing and submission

Baseline: **7 participants, 8 vehicles, 5 cars, 3 motorcycles** using the [synthetic mapping](01_SYSTEM_OVERVIEW.md). U007 has V007 and V008. No real participants, credentials, images, plates or RFID values enter shareable fixtures/evidence.

## Independent test procedure

1. Record module commit, exact runtime/dependency resolution, candidate/approved contract version and fixture version. Neither local tree exposes a Git commit; final QA statically inspected the sibling foundation. Future module results must supply a release/source identifier and tested dependency versions.
2. Inject mock transport, fake UTC clock and mock repositories/streams. Use local synthetic observations, no private data or live networking. Initialize no active visit/assignment; occupancy is fresh and independently configurable.
3. For access scenarios, create a fake backend-issued attempt with registered gate/lane/direction. Submit one plate or RFID observation and, for entry only, a face result referencing its exact trigger. Assert the intermediate receipt/pending state.
4. Inspect the decision and any held assignment. Assert there is **no visit yet**. Inject an independent mock passage only when the current decision/scope/deadline permits it; then verify one committed visit/assignment. For exit assert no release until independent departure.
5. Exercise retries with identical event UUID/body/time, altered-body conflicts, time advancement past expiry, wrong lane/trigger, unavailable service and reconnection. Verify effect counts and final state, not only HTTP codes.
6. Record sanitized inputs, outputs, event/correlation/request/visit/vehicle IDs, assertions and actual result. PASS requires every assertion; FAIL includes issue/owner; NOT RUN/BLOCKED/SIMULATED are never live passes.

Network mock tests add HTTP/schema validation once QA delivers `integration/mocks/`. Real provider tests require approved interfaces and gated controls, and are future owner/team work; do not probe current protected APIs to fill gaps. PostgreSQL concurrency testing remains backend-owned. This documentation task performs only static documentation checks, with no application/full regression/recovery/device runs.

## Shared scenario register

IDs T01–T20 retain their previous scenario meaning; T21–T32 extend it. Contract IDs refer to [the provisional register](02_INTEGRATION_CONTRACTS.md). **Every row currently has result NOT RUN; evidence not yet submitted.** The Evidence column specifies the required artifact, not a claim that it exists. Actual-backend variants are BLOCKED by [the gate register](06_API_STATUS_AND_BLOCKERS.md). Each team writes its module unit tests plus the indicated mock producer/consumer tests.

| ID / scenario | Producer → consumer | Contract | Expected assertions | Test owner | Required pass/fail evidence |
|---|---|---|---|---|---|
| T01 successful car entry | Plate + face + passage → backend → apps | ATTEMPT/PLATE/FACE/ENTRY/ASSIGN | Valid synthetic car/user; hold after permission, one visit only after independent crossing | Plate/face/backend + QA | Stage snapshots, trigger/vehicle/visit IDs, effect counts |
| T02 plate/face mismatch | Plate + wrong face → backend/desktop | PLATE/FACE/REVIEW | Deny unauthorized pairing; no gate, hold/visit or authorization reassignment | Face/backend | Decision/reason and zero-effect assertions |
| T03 unknown vehicle | Unknown synthetic plate → backend | PLATE | Known OCR text with no vehicle is denied; no auto-registration | Plate/backend | Receipt vs decision and unchanged lookup records |
| T04 successful motorcycle entry | RFID + matching face + passage → backend | RFID/FACE/ENTRY | Test U002/V002, U004/V004, U006/V006; pending before face, visit after passage | Hardware/face/backend | All three synthetic scan chains and visit IDs |
| T05 RFID/face mismatch | RFID + different face → backend | RFID/FACE | Backend denies mismatch; scanner cannot choose user or vehicle | Hardware/face/backend | Linked scan/trigger and zero actuation/visit |
| T06 revoked RFID | Revoked mock credential → backend | RFID | Deny even if face matches; no ordinary guard override | Hardware/backend | Revocation fixture and denial state |
| T07 duplicate entry | Repeated vehicle encounter → backend | ATTEMPT/PLATE/FACE | No competing live entry/assignment; current source indexes allow one active registered visit per user/vehicle; no duplicate live assignment per user | Backend | Separate attempts, effect counts and applied policy |
| T08 exit without active visit | Plate or RFID → backend | PLATE/RFID/EXIT | Deny absent eligible active visit; no facial exit task | Backend/hardware/plate | Decision and unchanged history |
| T09 full preferred lot/fallback | Synthetic reference case + occupancy → backend/apps | PRIORITY/AVAIL/ASSIGN | Existing ranking/compatibility chooses eligible fallback; no invented participant-building mapping | Occupancy/backend | Reference building case, lot order, chosen space |
| T10 all lots full | Occupancy/reference state → backend/apps | AVAIL/ASSIGN | Safe capacity review, no automatic gate/visit/overbooking | Backend/mobile/desktop | Full A–D snapshot and no permission effects |
| T11 normal occupancy | Camera mock/AI → backend → apps | OCCUPANCY/AVAIL | Smoothed available/occupied/unknown; history and versions ordered; no assignment mutation | Occupancy | Frames or safe fixture IDs, transition times, state history |
| T12 assignment conflict | Contradictory occupancy → backend/desktop | OCCUPANCY/ASSIGN/REVIEW | Conflict/reconciliation; active visit retained; claimed action freezes uncertain capacity | Occupancy/backend/desktop | Physical/allocation snapshots and rejected stale permission |
| T13 camera disconnect | Camera/heartbeat mock → backend/apps | HEARTBEAT/OCCUPANCY/DEVICE | Offline/stale becomes effective unknown; reconnect needs fresh observation/boot | Occupancy/desktop | Fake-clock offline/recovery timestamps and versions |
| T14 backend unavailable | Fault transport → AI/ESP32/apps | Common delivery rules | Bounded queue/backoff, visible offline, no gate/auto mock-success fallback; safe same-ID retry | All consumers + QA | Attempt times, queue counters, zero-output assertions |
| T15 duplicate events | Replaying producer → mock backend | Event envelope/ENTRY/EXIT | Same ID/body one effect; changed body conflict; repeated crossing no second visit | Backend/all producers | Replays, response flags, effect/claim counts |
| T16 competing spaces | Two synthetic car attempts → backend | ATTEMPT/ASSIGN/ENTRY | Only one hold/assignment for last compatible space; no process-only lock claim | Backend/QA | Mock interleave proof; future real PostgreSQL evidence separately blocked |
| T17 guard review | Desktop guard → backend | REVIEW | Approve re-evaluates resolved evidence; deny/escalate audited; stale version rejected; no bypass of hard failures | Desktop/backend | Actions/versions/audit and no visit before passage |
| T18 WS reconnect | Fake stream + snapshots → mobile/desktop | WS/SELF/AVAIL/ASSIGN | Visible stale state, bounded reconnect, refetch even with no frame, ignore duplicate/old versions | Mobile/desktop | Mock disconnect/version assertions; real WS variant blocked until supported |
| T19 unauthorized roles | Student/device/guard mock principal → backend/desktop | AUTH/REVIEW/AUDIT | Student cannot guard/admin; device cannot account; guard cannot admin; UI hiding is insufficient | Backend/desktop/mobile | Role matrix, refusal bodies and no writes/data leakage |
| T20 successful car exit | Exit plate + independent departure → backend/apps | PLATE/EXIT/HISTORY | Exact active V001 visit stays active until departure; then closes/releases once; no face | Plate/backend/mobile | Pre/post visit timestamps and replay evidence |
| T21 successful motorcycle exit | Exit RFID + departure → backend/apps | RFID/EXIT/HISTORY | Exactly eligible motorcycle visit closes after departure; no face or plate | Hardware/backend | Scan-to-visit link and absent face/OCR task |
| T22 U007 two distinct cars | V007 then V008 + U007 face → backend | PLATE/FACE/ENTRY/EXIT | Same user UUID, separate vehicle/attempt/visit/assignment; sequential flows; no merged sessions | Plate/face/backend | Both plate resolutions, IDs and two separate histories |
| T23 all registered vehicles in mobile | Mock U007 Profile → mobile | SELF | One account displays V007 and V008; no assertion of two active visits | Mobile | Widget/navigation assertions and sanitized screenshot |
| T24 vehicle-specific history | Mock/backend visit projections → mobile/desktop | HISTORY | V007/V008 filters preserve separate visits; shared vehicle does not leak other driver's history | Mobile/desktop/backend | Filter requests and expected row/vehicle IDs |
| T25 many authorized users for one vehicle | Extra synthetic authorization fixture → backend | PLATE/FACE/SELF | Domain authorization proposal supports valid links; actual registration lookup refuses multiple owners with OWNERSHIP_AMBIGUOUS; expired/unauthorized admission link denies | Backend/face | Temporary link fixture and both allowed/denied cases; base population unchanged |
| T26 unknown/ambiguous person | Unknown/no/multiple face → backend | FACE | No invented user ID; review/no automatic permission; low-confidence separation | Face/backend | Status/nullable fields, score calibration and zero gate output |
| T27 expired authorization | Expired link/attempt/decision → backend/consumer | ATTEMPT/ACTUATE/REVIEW | Expired registration link cannot grant; stale decision cannot actuate or close visits | Backend/hardware/desktop | Fake-clock deadlines and rejection/effect assertions |
| T28 closed security/privacy gates | Synthetic unapproved principal → protected interface boundary | P01–P06 actual gate/AUTH proposal | Refusal, no records disclosed or modified; no real credentials or probing; default auth is 401 AUTHENTICATION_REQUIRED; independent privacy refusal is 503 SERVICE_UNAVAILABLE; no live probe | Backend/privacy + QA | Mock actual refusal envelope now; approved future provider evidence separately |
| T29 interleaved lanes/triggers | Two plate/RFID/face streams → backend | ATTEMPT/TASK/FACE | Swapped trigger/lane/correlation is rejected; no nearest-time pairing | Face/plate/hardware/backend | Interleaved IDs and scope rejection assertions |
| T30 ESP32 network loss/reboot | Fault Wi-Fi/transport mock → firmware/backend | RFID/HEARTBEAT/ACTUATE | No stale/queued opening, same scan ID retry, consumed decision survives reboot or revalidates | Hardware | Fake output count, durable journal/revalidation and retry trace |
| T31 stale/out-of-order occupancy | Old boot/sequence/camera frames → backend/apps | OCCUPANCY/HEARTBEAT | Old data never becomes fresh or overwrites newer state; full/unknown spaces unavailable | Occupancy/backend | Per-space sequence/boot timeline and stale UI |
| T32 withdrawal and dataset access | Synthetic revocation instruction → face/cache boundary | Protected enrollment port (unimplemented) | Restrict access, invalidate templates/caches, delete per approved policy; no operational restore run | Face/privacy/backend | Synthetic access/deletion checklist; real procedure evidence supplied by owner |

## Metrics and acceptance

Add mock compatibility checks for the actual P01–P06 DTOs/envelope separately from candidate event tests: U007's `vehicles` contains distinct V007/V008 codes; no UUID/role/building/link-validity keys are fabricated; inactive registration never means admission; a guard/device principal is refused; default auth and independent privacy gates retain actual codes; invalid body versus invalid path produces the documented 422/409 distinction; no participant mutation is treated as an idempotent event. Check health `scope:phase_1_foundation` and `contract_version:pending` without treating ready/DB-ping as business readiness. These are future synthetic mock/provider requirements, not tests executed by this review.

AI teams report held-out detection precision/recall, OCR exact match/unknown handling, face false-accept and false-reject rates, occupancy per-state confusion/transition latency, processing and delivery latency, and tested hardware/lighting. Record denominators, calibration version, splits and limitations. Seven potential participants are not proof of model accuracy or approved enrollment. Toy vehicles and mocked scores cannot establish campus performance. Numeric release thresholds require recorded team/supervisor agreement before final evaluation.

Apps test providers, navigation, DTO decoding/null/error states, secure-store abstraction and mock integration flows. Firmware tests debounce/serialization, pending state, idempotent retry, wrong direction, expired/replayed decisions, network loss and inactive output. Backend owns future authorization, role, PostgreSQL transaction/concurrency and provider tests. Tests proposed here are requirements, not claims of execution.

## Handoff deliverables and submission procedure

1. Place source/tests/config templates in the assigned module path; no duplicate backend, schema or contracts. Supply README with clean setup, exact install/run/test commands, entry point, chosen toolchain, ownership and mock/real selection.
2. Supply dependency locks and model/firmware manifests with version, license, checksum and supported hardware. Keep private datasets and output directories excluded; share only synthetic fixtures and sanitized metrics.
3. Complete unit and mock tests, attach actual command output and scenario results. Record unsupported/blocked real adapters explicitly; no fabricated PASS, live login or WS claim.
4. Open a module handoff PR in the implementation repository. Include problem/result, paths, candidate or approved contract commit, input/output examples, validation, privacy impact, limitations, blocker owners and retest dates. Contract changes need a separate coordinated review before connection.
5. Module lead, backend counterpart, QA and integration lead review; face/data work also needs privacy custodian, hardware/network work operations as applicable. Resolve requested changes and rerun only affected checks. Tag the tested integration candidate with a manifest after approval. No publication/deployment or gate activation is implied by submitting docs.

Evidence target is planned `integration/evidence/<run_id>/TNN/`; no such runner/artifacts exist here. A minimal sanitized result record:

```json
{"scenario_id":"T22","result":"NOT_RUN","owner":"plate-face-backend-qa","fixture_version":"synthetic-2026-10-30.1","contract":"CANDIDATE-2026-10-30.2","commit":null,"scope":"mock","event_ids":[],"correlation_ids":[],"assertions":[],"evidence":[],"blocker":"Module implementations are not present in this snapshot"}
```

Before integration, every deliverable checklist in the module guide must be supported by a file, test result or named approval record. Missing live evidence stays BLOCKED even when the mock scenario passes.
