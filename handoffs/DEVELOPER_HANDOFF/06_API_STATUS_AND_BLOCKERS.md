# API status, evidence gaps and blockers

Final QA: 2026-10-30. Configuration: **7 participants, 8 vehicles, 5 cars, 3 motorcycles**; U007 owns V007 and V008. Target demonstration: **December 1–7, 2026**, conditional on the gates below.

## Source and readiness verdict

The sibling `AI_Campus_Parking_System/` is accessible and was inspected **read-only**. It contains registered health/participant routes, schemas, ORM/migrations, proposed contract files, the participant-import integration report and blocking consumer scaffolds. This supersedes the previous source-unavailable finding. Neither local tree has available Git metadata; file hashes identify inspected evidence. No source, contract, backend guide, private input, authentication, database or Phase 4 implementation was changed or executed.

- **READY_FOR_MOCK_DEVELOPMENT:** all six teams can begin implementing against the documented mocks/ports and existing scaffolds. This means coding readiness, not an already runnable mock service, installable AI package, initialized Flutter app or compilable firmware.
- **READY_FOR_REAL_API_INTEGRATION:** no consuming module qualifies. Two health handlers are source-verified and unprotected for monitoring only; no running deployment was tested.
- **BLOCKED_PENDING_CONTRACT_VERIFICATION:** all real business integrations. Source verification is now complete for existing participant/health operations, but business HTTP/WS contracts and implementations, approved auth/privacy/device controls and operational readiness remain missing.

## Interface readiness

| Surface | Classification | Verified finding / development path |
|---|---|---|
| H01/H02 health | `IMPLEMENTED_AND_AVAILABLE` for monitoring | Exact registered GETs and Phase 1-only DTOs in [register](02_INTEGRATION_CONTRACTS.md); runtime reachability and DB state untested |
| P01–P06 participant lookup/maintenance | `IMPLEMENTED_BUT_GATED` | Six exact methods/paths/DTOs verified; hard-closed auth 401 and independent privacy 503; no bypass enabled |
| AUTH, PLATE, FACE, RFID, OCCUPANCY, ATTEMPT, ACTUATE, ENTRY/EXIT, business reads/reviews/devices/WS | `PROPOSED_PENDING_APPROVAL` contracts; handlers `NOT_IMPLEMENTED` | 28 route suggestions have no registered handler. Twelve JSON schema files are pending, not approved; OpenAPI is comments only. Use one candidate mock set. |
| Network mock, enrollment/cache/evidence distribution, consumer behavior | `NOT_IMPLEMENTED` | Scaffolds/placeholders only; no runnable mocks or functional client/inference/firmware |
| Deployed source/configuration or an unsupplied future revision | `UNVERIFIED_SOURCE_UNAVAILABLE` | Local inspection cannot establish a deployment identity, enabled controls or runtime state. No inspected local handler is labeled source-unavailable. |

Actual participant data has code-only registration DTOs, `admission_evaluated:false`, no UUID/role/building/visit/link-validity projection and no event retry protocol. Student reads are self-only; administrator may maintain; guard/device roles are refused. The ORM permits many-to-many links, but this registration lookup refuses multiple distinct owners. Do not substitute it for valid delegated-authorization reads or an AI observation interface.

## Blocker register

| ID | State / unresolved work | Responsible lead | Closure evidence / what can proceed |
|---|---|---|---|
| B01 | Existing route/DTO source inspection **resolved**; missing business handlers still block integration | Backend owner | Implement only separately approved business surfaces; existing six gated participant + two monitoring contracts are documented |
| B02 | Import report/source inspected; actual participant access/import/activation **blocked** | Backend + privacy custodian | Purpose-specific consent/access/retention/withdrawal policies and exact-target approval; no private dataset needed for developer handoff |
| B03 | All business HTTP/WS contracts **pending approval**; plate format 2–12 vs participant/storage 1–20 remains incompatible at boundaries | Steward + backend + affected teams | Approved contract record/version and provider/consumer evidence, including format limits. Proposed event files already exist; do not generate competing files. |
| B04 | Application account/device authentication/privacy bridge **not implemented**; SEC-01/SEC-02 hardening remains OPEN | Backend/security | Separate authenticated-principal/session/device implementation plus runtime least-privilege and SQL-function hardening evidence. These are distinct requirements. |
| B05 | Real biometric enrollment/training/retention/withdrawal **unapproved** | Privacy + owner/supervisor | Separate consent for each purpose, restricted storage and approved deletion/access workflow; synthetic coding can proceed |
| B06 | Current visit constraints **verified**; richer read projections/mapping unresolved | Backend + app/AI leads | ORM allows one active registered visit per user and per vehicle, live assignments unique per user/vehicle/space/attempt. Mock U007 sequential visits now; delegated reads and code-to-UUID mapping need a contract. |
| B07 | Device scopes, actual camera/space map, thresholds and trusted passage integration **pending** | Hardware/AI + backend | Reviewed device/config/calibration/passages protocol and evidence before physical action; fake ports now |
| B08 | Shared mock runner and module setup **not implemented** | QA + module owners | Replace placeholder manifests/entry points, initialize Flutter safely, resolve firmware staging and deliver synthetic mocks/tests |
| B09 | History/lookup/WS/evidence extension contracts **missing** | Backend + app leads | Exact role-filtered DTOs, errors, filters, reconnect/resync and authorization evidence; verified registration DTOs cover only narrow P01–P04 |
| B10 | Existing owner operational/recovery/security gates **unchanged** | Owner/operations | Current owner-controlled readiness/sign-off; no recovery tests, hardening changes or gate enablement in this QA task |
| B11 | Exclusive compatibility requirement vs legacy schema allowance **open implementation gap** | Backend + occupancy/apps | Current requirement allows only car-only/motorcycle-only; ORM still permits legacy mixed. Consumers/mocks use exclusive types; any forward migration needs separate owner review. |

## Immediate team work and prerequisites

Plate/face/occupancy teams can implement capture, model ports, synthetic inference observations and retry/state tests after replacing their non-installable package/lock placeholders. Mobile/desktop can preserve feature folders and initialize the existing comments-only Flutter foundations, then add Riverpod/repositories/UI/widget tests. Hardware can implement scan/transport/fake-output logic and host tests; the profile/source-staging arrangement is unresolved and the current sketch deliberately fails compilation.

The shared network mock is reserved README content only. No producer/consumer can be described as operational merely because field names match. Real entry/exit still requires approved observations, identity/vehicle checks, compatible space decision, optional authorized action, independent passage and an atomic visit/assignment commit. Participant registration/lookup performs none of these admission steps.

## Historical material and scope

The protected local [backend task brief](../FastAPI%20Backend%20and%20PostgreSQL%20Database.md) retains old population and 19-table instructions as historical input. The sibling has its own backend guide and implementations; neither was edited. The local package does not acquire a backend tree/guide by this QA update.

The source declares 27 application tables across domain/guest model files; that is a static declaration count, not a live database census or authorization to implement guest flows. Old 19-entity and SDK targets in shared docs are labeled historical. Guest/optional-car-RFID requirement amendments in source do not supply operational routes or technical-contract approval; this package's registered-student scope is unchanged.

Use [CANDIDATE-2026-10-30.2](02_INTEGRATION_CONTRACTS.md) for coordinated mock DTO review. The QA revision corrects role spelling and exclusive compatibility in documentation-only read projections, moves health to its actual source contract, and adds the verified participant DTOs. Existing event schema bytes and proposed wire literal `1.0.0` are untouched. See [review findings and exact changes](07_DOCUMENTATION_REVIEW.md).
