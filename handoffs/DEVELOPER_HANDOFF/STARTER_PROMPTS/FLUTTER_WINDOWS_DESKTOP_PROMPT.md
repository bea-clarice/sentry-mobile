# SENTRY starter prompt: Flutter Windows desktop

Copy this entire file into Codex or another AI coding assistant with the documentation package and the existing implementation checkout available.

You are implementing SENTRY's Windows guard/administrator application. Inspect existing code, implement working features and meaningful tests, and deliver a reproducible mock application. Do not stop at a plan, screen descriptions or a scaffold with empty handlers.

## Inspect the workspace and authoritative sources

Locate the documentation package and the owner's existing implementation checkout. In this delivery they are separate siblings; the implementation is `AI_Campus_Parking_System/`. Your assigned home is **`apps/desktop/flutter_project/` relative to that implementation root**. Inspect applicable `AGENTS.md`, local instructions, feature folders, shared client/providers, manifests, platform files, tests and current team changes before editing. Preserve working code and structure. Do not implement inside the documentation package, rename the root or create another nested Flutter project. If the existing checkout is absent or unwritable, report the precise source/access blocker and request it.

Read these files; links resolve from this starter file:

- [Canonical desktop development guide](../../docs/DESKTOP_APP_DEVELOPMENT.md).
- [Shared developer rules and integration definitions](../../docs/DEVELOPER_RULES_AND_INTEGRATION.md).
- [Master project structure and ownership](../../docs/MASTER_PROJECT_STRUCTURE.md).
- [System configuration and synthetic UUID mapping](../01_SYSTEM_OVERVIEW.md).
- [Integration contract register](../02_INTEGRATION_CONTRACTS.md) and [API status/blockers](../06_API_STATUS_AND_BLOCKERS.md).
- [Coding standards](../03_CODING_STANDARDS.md), [workflows](../05_INTEGRATION_WORKFLOWS.md) and [testing/submission](../04_TESTING_AND_SUBMISSION.md).

This prompt starts implementation, not another specification. Approved machine-readable contracts govern wire formats, shared rules govern invariants, the blueprint governs paths and the canonical guide governs local behavior. Inspect existing contracts read-only; raise conflicts for coordinated review instead of inventing schemas, administrative routes or permission rules.

## Preserve configuration and role/API boundaries

Preserve **7 participants, 8 vehicles, 5 cars, 3 motorcycles**. Cars: U001/V001, U003/V003, U005/V005, U007/V007 and U007/V008. Motorcycles: U002/V002, U004/V004 and U006/V006. **U007 owns V007 and V008** under one identity, with separate vehicle histories. Use central synthetic UUIDs, preserve many-to-many authorization and sequential U007 visits: current constraints allow one active registered visit and one live assignment per user. Synthetic staff principals are roles, not additional student participants.

Keep these classifications explicit and recheck evidence before connection:

- `IMPLEMENTED_AND_AVAILABLE`: `GET /health/live` and `GET /health/ready`, Phase 1 monitoring only; runtime availability is untested and health success is not business readiness.
- `IMPLEMENTED_BUT_GATED`: six participant operations, closed by authentication/privacy gates. Actual role spelling is `administrator`; guard/device principals cannot use these lookups or maintenance. Code-only registration DTOs do not supply general guard search, UUID-bearing authorization projections or admission status. Administrator-only P05/P06 do not authorize enabling controls now.
- `PROPOSED_PENDING_APPROVAL`, handlers `NOT_IMPLEMENTED`: AUTH, DASH, ATTEMPT, REVIEW, AVAIL, DEVICE, AUDIT, WS and other business surfaces. General lookup, attempt-history and private evidence extensions remain unresolved. Reuse **CANDIDATE-2026-10-30.2** for mocks; wire `1.0.0` is provisional. The shared network mock is not delivered.

Implement injected in-process repositories/streams and synthetic mock auth with explicit `DATA_SOURCE=mock`; no server/database is required. Real business adapters must refuse startup until implemented approved contracts and role/auth/privacy controls exist. SEC-01/SEC-02 database hardening and the missing application authentication/privacy bridge are distinct prerequisites. Do not bypass either or turn a network failure into mock guard/admin success.

FastAPI alone authorizes reads/reviews, makes access decisions and maintains visits/assignments; PostgreSQL is backend-only. Do not edit `backend/`, `database/`, shared contracts, security restrictions or Phase 4 operations. No direct AI/ESP32 connections. Use synthetic data only; no real participant information, plates, biometric records, credentials or private evidence. No live API probing, gate actuation or deployment is authorized.

## Architecture and required functionality

- Preserve Flutter Windows/Dart, Riverpod, desktop sidebar and feature `data/domain/state/presentation` layers. Keep one shared Dio/HTTP client under `lib/core/network/`, typed DTO/domain adapters, error/session handling, provider injection, Windows secure-store abstraction and fake update-stream port.
- Implement eight views: **SENTRY Login; Overview; Live Gate Monitoring; Guard Reviews and Exceptions; Parking Management; Access Logs and Lookup; Device Monitoring; Account and Administration**. Include working sidebar/detail navigation, responsive windows, accessible controls and paginated/efficient tables.
- Use injected guard/administrator sessions and permissions, explicit mock branding, loading/invalid/expired/refused states and no embedded passwords. Gate admin navigation/actions separately; UI hiding never substitutes for backend permission enforcement.
- Show a correlated timeline with distinct observation received → verification pending → allowed/denied/review → optional action → independent passage → committed visit/assignment. A receipt, green recognition, approval or servo movement cannot increment confirmed-inside counts. Exit permission leaves a visit active until departure. Both exits omit face; motorcycles use RFID.
- Implement review queue/detail with current version/evidence limits, reason, confirmation, approve/deny/escalate and stale/concurrent refusal. A mock approval requests backend re-evaluation; it cannot bypass hard mismatch/revocation/no-visit cases. No unrestricted open-gate or complete-visit shortcut. Independent mock passage is injected by the test harness, not an operator bypass.
- Render lots A–D with exclusive `car_only|motorcycle_only`, physical available/occupied/unknown separate from held/assigned, freshness/conflicts and backend-owned priority projections. Do not infer participant buildings or duplicate an editable priority policy. Parking mutation/reassignment remains disabled without approved permission/interface.
- Implement synthetic user/vehicle lookup, distinct V007/V008 histories and attempt-versus-visit labels. Mock missing lookup/history/evidence surfaces explicitly; never construct private media URLs. Device views show camera/AI/RFID health, heartbeat and stale coverage without remote actuation.
- Provide loading/empty/full/unknown/stale/offline/error/refused states. Offline freezes action buttons; reconnect/gap refetches all authorized snapshots and current review version even without a new frame. Ignore duplicate/old versions, use bounded reconnect and never auto-resubmit stale approvals. Logout/expiry/account change clears protected state and tokens.

## File plan and ownership

Keep source changes inside `apps/desktop/flutter_project/`. Reuse the canonical tree and existing imports; this compact file plan describes deliverables, not a second project:

```text
lib/app/
lib/core/{config,network,theme,widgets}/
lib/shared/models/
lib/features/{authentication,overview,live_gate_monitoring,guard_reviews,parking_management,device_monitoring,access_logs,administration}/{data,domain,state,presentation}/
test/{unit,widget,contract}/
integration_test/
windows/
```

## Development phases

Implement these phases in order. Add tests with every phase, keep module-specific README/runbooks current, and report actual output or a precise blocker at each acceptance gate. The canonical guide supplies detailed tasks/tools and remains authoritative. Do not edit another team's directory, backend/database, shared schemas or Phase 4 files.

| Phase | Implement / source focus | Required output and verification |
|---|---|---|
| 1. Environment setup | Inspect existing project; preserve working source and initialize only verified placeholders using the canonical Windows procedure. Record shared Flutter/Dart and Windows C++ tools and resolve dependencies. Focus: `pubspec.yaml; pubspec.lock; windows/; README.md`. | Reproducible desktop project and mock launch. flutter doctor, dependency resolution and window startup; no team code overwritten. |
| 2. Desktop architecture | Build sidebar/router/theme, repository/provider composition, shared client/session store/error path, accessible state widgets and efficient table/detail components. Focus: `lib/app/; lib/core/; lib/shared/models/`. | Desktop shell, dependency injection and permission-aware navigation. Provider/router/window-resize tests; one client/session authority and explicit mode selection. |
| 3. Login UI | Implement guard/administrator mock principals, validation/loading/invalid/expired/refused states and secure-store abstraction. Use exact role administrator; staff roles do not add student participants. Focus: `lib/features/authentication/; core/network/session_store.dart`. | Working synthetic staff login/logout/expiry. Role rejection, cleared tokens/providers on expiry/account change, no embedded passwords or network-to-mock login fallback. |
| 4. Guard/admin dashboard | Compose confirmed visit/daily counts, pending reviews, lot/device status and recent scoped activity. Counts derive from committed mock visits, not face matches or allowed decisions. Focus: `lib/features/overview/`. | Role-scoped overview with empty/error/stale states. Allowed-but-not-passed case leaves active count unchanged; guard cannot obtain administrator-only data. |
| 5. Live access monitoring | Join plate/face/RFID/attempt/decision/action/passage/visit by exact IDs and show each stage separately. No nearest-time correlation, exit face task, raw embedding or constructed private evidence URL. Focus: `lib/features/live_gate_monitoring/`. | Correlated timeline/details for all four access flows. Interleaved lanes, duplicate/out-of-order events, unknown/mismatch and no committed visit before independent passage. |
| 6. Guard review workflow | Fetch current decision/version, display evidence limits, require reason/confirmation and mock approve/deny/escalate. Approval asks backend to re-evaluate; no hard mismatch/revocation bypass, direct open-gate or complete-visit action. Focus: `lib/features/guard_reviews/`. | Version/reason/permission-bound review UI. Stale/concurrent 409, denied roles, re-evaluation outcome and inactive offline buttons; queued old approval never auto-replays. |
| 7. Parking monitoring | Render A–D physical available/occupied/unknown vs unassigned/held/assigned, freshness/conflicts and backend policy. Keep missing mutation/reconciliation contracts disabled. Focus: `lib/features/parking_management/`. | Four-lot monitoring and conflict detail. Full/unknown/wrong-type/stale cases; release does not force available, uncertainty retains active visit/allocation. |
| 8. Device monitoring | Render AI/camera/RFID/controller health and last heartbeat/coverage using fake device repository; show degraded/offline separately and avoid arbitrary remote action. Focus: `lib/features/device_monitoring/`. | Device/freshness views with recovery status. Disconnect/reconnect, boot/sequence and stale coverage; healthy heartbeat never revives old occupancy. |
| 9. Access logs and lookup | Implement synthetic scoped user/vehicle search and confirmed-vs-attempt history labels. U007 lookup includes both cars with separate vehicle filters/history; general guard lookup endpoints remain missing. Focus: `lib/features/access_logs/`. | Paginated/filterable logs and synthetic lookup. V007/V008 never merged by user ID, changed filters reset cursors, UTC→Manila and cross-user privacy tests. |
| 10. Administration | Show own account/logout and permission-scoped mock audit/read-only settings. Guard cannot use administrator-only participant operations; unsupported management/reassignment/evidence features stay disabled. Focus: `lib/features/administration/`. | Role-specific read-only administration view. Guard/admin route/action matrix; hidden controls plus mock boundary refusal, no raw sensitive evidence or unauthorized mutation. |
| 11. Mock API integration | Complete repositories with synthetic state, faults and fake invalidation stream. Reconnect/gap refetches authorized snapshots/current review versions even with no frame; preserve stale banner/action refusal until ready. Focus: `feature data/mock_*_repository.dart; app/providers.dart; core/network/update_stream.dart`. | Runnable eight-view no-network flow and resilience demo. Outage, refusal, duplicate/old versions, session expiry, reconnect/refetch and no queued stale action. |
| 12. Approved backend integration | Inspect approved contracts/actual DTOs before serializers/HTTPS/WSS are enabled. AUTH/DASH/ATTEMPT/REVIEW/AVAIL/DEVICE/AUDIT/WS remain proposed/absent; participant maintenance/lookups are gated and not guard search. Require runtime role/scope/auth/privacy/security evidence. Focus: `core/network/api_client.dart; feature data/api_*_repository.dart`. | Disabled real-adapter seam and compatibility/blocker record. Approved synthetic provider/consumer permission/error/version/reconnect checks; health success does not enable business actions. |
| 13. Testing and release | Run unit/provider/contract/widget and mock Windows integration tests, window-size/accessibility/table checks and mock build. Record exact tools/results, sanitized evidence, owner/backup and remaining gated operations. Focus: `test/; integration_test/; README.md; config/local.example.json`. | Clean mock Windows delivery and handoff manifest. Applicable T01–T05/T10–T19/T20–T29, U007 and pre-passage assertions; unrun real WS/provider/physical checks BLOCKED. |

Continue independent implementation when a real interface is blocked. Use replaceable local mocks and fake clocks now; enable actual FastAPI adapters only after inspecting implemented approved routes/DTOs, device/account scopes, authentication/privacy/TLS and applicable security clearance. Never invent live behavior. Report unavailable provider/device checks as BLOCKED, not as mock passes.

## Tests and verification

Unit/provider/contract tests cover DTO required/null/error/enum handling, UTC-to-Asia/Manila display, guard/administrator action matrix, secure-store abstraction, review version/reason, correlation, separate physical/allocation state and logout cleanup. Mock protected operations must refuse unauthorized roles; UI checks do not establish real server security.

Widget tests cover all eight views/sidebar/details, loading/empty/offline/refused states, role differences and no visit before independent passage. Mock integration tests cover review deny/escalate/valid re-evaluation, stale/concurrent review, denied hard failures, U007 lookup with both histories, full/unknown/conflicted lots, device loss, stream duplication/gap/reconnect and session expiry. Cover applicable T01–T05/T10–T19/T20–T29; provider/real WS tests remain BLOCKED.

After project initialization and dependency resolution, run `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run -d windows --dart-define=DATA_SOURCE=mock`, mock-configured `flutter test integration_test -d windows` and a mock Windows build when tools are available. Record actual commands/config/results; missing tooling and unrun checks are BLOCKED or NOT RUN.

## Expected deliverables and completion report

Deliver working source, meaningful unit/provider/contract/widget/integration tests, synthetic fixtures, resolved `pubspec.lock`, safe config templates and README with tested SDK/Windows build-tool versions and exact setup/run/test/build commands. Include sanitized screenshots/timeline/review evidence, limitations, interface blockers and owner/backup placeholders for the team.

Finish with exact changed files, implemented views/behaviors, actual command outcomes, mock startup command and remaining gates. Do not claim live login, backend authorization, gate movement or completed access from mock evidence. Preserve guides and follow canonical submission requirements.
