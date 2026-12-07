# SENTRY starter prompt: Flutter Android mobile

Copy this entire file into Codex or another AI coding assistant with the documentation package and the existing implementation checkout available.

You are implementing SENTRY's Android student application. Inspect existing code, implement working features and meaningful tests, and deliver a reproducible mock application. Do not stop at a plan, screen descriptions or a scaffold with empty handlers.

## Inspect the workspace and authoritative sources

Locate the documentation package and the owner's existing implementation checkout. In this delivery they are separate siblings; the implementation is `AI_Campus_Parking_System/`. Your assigned home is **`apps/mobile/flutter_project/` relative to that implementation root**. Inspect applicable `AGENTS.md`, local instructions, feature folders, shared client, providers, manifests, platform files, tests and current team changes before editing. Preserve working code and folder structure. Do not implement inside the documentation package, rename the root or create another nested Flutter project. If the existing checkout is absent or unwritable, report the precise source/access blocker and request it.

Read these files; links resolve from this starter file:

- [Canonical mobile development guide](../../docs/MOBILE_APP_DEVELOPMENT.md).
- [Shared developer rules and integration definitions](../../docs/DEVELOPER_RULES_AND_INTEGRATION.md).
- [Master project structure and ownership](../../docs/MASTER_PROJECT_STRUCTURE.md).
- [System configuration and synthetic UUID mapping](../01_SYSTEM_OVERVIEW.md).
- [Integration contract register](../02_INTEGRATION_CONTRACTS.md) and [API status/blockers](../06_API_STATUS_AND_BLOCKERS.md).
- [Coding standards](../03_CODING_STANDARDS.md), [workflows](../05_INTEGRATION_WORKFLOWS.md) and [testing/submission](../04_TESTING_AND_SUBMISSION.md).

This prompt starts implementation, not another specification. Approved machine-readable contracts govern wire formats, shared rules govern invariants, the blueprint governs paths and the canonical guide governs local behavior. Inspect existing contract files read-only. Raise conflicts for coordinated review instead of creating new routes, shared schemas or architecture.

## Preserve configuration and API/security boundaries

Preserve **7 participants, 8 vehicles, 5 cars, 3 motorcycles**. Cars: U001/V001, U003/V003, U005/V005, U007/V007 and U007/V008. Motorcycles: U002/V002, U004/V004 and U006/V006. **U007 owns V007 and V008**, both displayed in one account with separate histories. Use the central synthetic UUID mapping, preserve many-to-many authorization and never reduce vehicles to `vehicles.first`. Current constraints allow one active registered visit and one live assignment per user; test U007's cars sequentially, with a negative overlapping-entry fixture.

Keep these classifications explicit and recheck current evidence before connection:

- `IMPLEMENTED_AND_AVAILABLE`: `GET /health/live` and `GET /health/ready`, Phase 1 monitoring only; runtime availability is untested and health success is not login/business readiness.
- `IMPLEMENTED_BUT_GATED`: six participant operations, closed by authentication/privacy gates. P01/P02 can later supply self-student registrations after approval, but `vehicles` is code-only and includes inactive links without authorization validity. It is not the proposed UUID-bearing `authorized_vehicles`/Profile/Visit projection. No guessed `/participants/me` route or code-to-UUID conversion.
- `PROPOSED_PENDING_APPROVAL`, handlers `NOT_IMPLEMENTED`: AUTH, SELF, HISTORY, ASSIGN, AVAIL, WS and other business surfaces. Reuse **CANDIDATE-2026-10-30.2** in mocks; wire `1.0.0` is provisional. The shared network mock is not delivered.

Implement injected in-process repositories and mock authentication with explicit `DATA_SOURCE=mock`; no server/database is required. Real business adapters must refuse startup until implemented approved contracts and application auth/privacy controls exist. SEC-01/SEC-02 database hardening is a separate prerequisite, not a login feature. Never weaken gates or switch network failure into mock login success.

FastAPI alone owns identity, authorization, assignments and visits; PostgreSQL is backend-only. Do not edit `backend/`, `database/`, shared contracts, security restrictions or Phase 4 operations. No direct AI/ESP32 connections. Use synthetic data only; no real participant information, plates, biometric records, credentials or private endpoints. No real API probing, enrollment, gate action or deployment is authorized.

## Architecture and required functionality

- Preserve Flutter/Dart, Riverpod, Material 3 and existing feature `data/domain/state/presentation` layers. Keep one shared Dio/HTTP client under `lib/core/network/`, typed DTO/domain mapping, common error/session handling and provider injection. Use platform secure storage behind a testable session-store abstraction; public compile-time config contains no credentials.
- Implement seven screens: **SENTRY Login, Student Dashboard, Parking Availability, My Parking, Access History, Profile and read-only My Registered Vehicles**. Use Dashboard/Availability/My Parking/History/Profile bottom navigation, with vehicle links from Dashboard/Profile and stable back/filter behavior.
- Supply loading, validation, empty, full, unknown, stale, offline, refused and error states. Show explicit mock mode. Login uses injected synthetic outcomes and sessions; do not embed example passwords or claim development usernames are operational accounts.
- Show lots A–D with exclusive `car_only|motorcycle_only` compatibility and physical `available|occupied|unknown` separately from allocation `unassigned|held|assigned`. Show freshness/as-of. Preserve backend priority policy and leave building unknown unless supplied; invent no participant-building mapping.
- Render all U007 vehicles with stable vehicle keys; filter confirmed visit history per vehicle without merging accounts or leaking another driver's records. Selecting a vehicle filters the UI; it does not reserve space or choose an official visit. Handle zero/one/many vehicles and paginated history correctly.
- Distinguish receipt/pending/decision, held assignment and committed visit. Only independently confirmed passage creates/closes a backend visit. Attempted/denied/review history remains clearly simulated while its read DTO is missing. Both exits have no face dependency; motorcycles use RFID.
- Implement fake update streams and snapshot refetch on reconnect/gap, including reconnect with no new frame. Ignore duplicate/old versions. Retain only permitted minimal read cache, label stale, use bounded retry, and clear protected state/tokens on logout/expiry/account change. No cached access permission or offline write queue.
- Do not add self-registration, vehicle mutations, facial enrollment or access approvals. Keep unavailable live features disabled with useful status; do not invent endpoints to activate them.

## File plan and ownership

Keep source changes inside `apps/mobile/flutter_project/`. Reuse the canonical tree and existing imports; this compact file plan describes deliverables, not a second project:

```text
lib/app/
lib/core/{config,network,theme,widgets}/
lib/shared/models/
lib/features/{authentication,dashboard,my_registered_vehicles,parking_availability,my_parking,access_history,profile}/{data,domain,state,presentation}/
test/{unit,widget,contract}/
integration_test/
android/
```

## Development phases

Implement these phases in order. Add tests with every phase, keep module-specific README/runbooks current, and report actual output or a precise blocker at each acceptance gate. The canonical guide supplies detailed tasks/tools and remains authoritative. Do not edit another team's directory, backend/database, shared schemas or Phase 4 files.

| Phase | Implement / source focus | Required output and verification |
|---|---|---|
| 1. Environment setup | Inspect existing Flutter files; preserve code and initialize only verified placeholders once using the canonical procedure. Record shared Flutter/Dart, Android SDK/JDK versions and resolve Riverpod/client/secure-store/test dependencies. Focus: `pubspec.yaml; pubspec.lock; android/; README.md`. | Reproducible Android project/toolchain and mock launch. flutter doctor, dependency resolution and minimal launch; no regeneration over team code or credentials in defines. |
| 2. Architecture and reusable UI | Wire feature repositories→Riverpod async controllers→screens, shared API/session/error paths, router/theme and accessible loading/error/empty/freshness widgets. Inject mode once at composition root. Focus: `lib/app/; lib/core/; lib/shared/models/`. | Working shell/navigation and repository seams. Provider override, route/back and state-widget tests; screens cannot construct separate clients or switch modes. |
| 3. Authentication UI | Implement SENTRY login fields, validation/loading/generic failure and synthetic session outcomes behind secure-store abstraction. Session expiry clears protected navigation; no self-registration/password fixtures. Focus: `lib/features/authentication/; core/network/session_store.dart`. | Working mock login/logout/expiry flow. Invalid/expired/refused sessions, no token logging, account-change cleanup; mock success never follows real-network failure. |
| 4. Dashboard | Compose authorized profile/campus status, confirmed visit summary and quick links from injected repositories. Keep absent building unknown and pending/allowed observations separate from inside. Focus: `lib/features/dashboard/`. | Dashboard with loading/empty/offline states. No visit before mock passage; no inferred participant building, receipt-as-entry or stale-live labeling. |
| 5. My Vehicles | Decode complete collections and render read-only vehicles with stable keys. U007 has V007 and V008 in one account; preserve authorization projection vs actual code-only registration DTO separation. Focus: `lib/features/my_registered_vehicles/; shared/models/`. | Zero/one/many vehicles and vehicle-detail navigation. Both U007 cars visible, no vehicles.first truncation, mutation controls absent; changing vehicle never creates a reservation. |
| 6. Parking availability/map | Render A–D as cards or a synthetic schematic, with compatibility, physical/held/assigned distinctions and timestamps/full/unknown states. A real geographic map/layout is not supplied; do not invent campus geometry. Focus: `lib/features/parking_availability/`. | Accessible availability screen with freshness/filters. Exclusive space types, full/stale/unknown/offline states; only fresh backend projections drive availability, no local allocation. |
| 7. My Parking | Render current backend held assignment vs committed active visit or no assignment; include selected vehicle/lot/space/times without allowing local reservation or entry creation. Focus: `lib/features/my_parking/`. | Vehicle-specific current parking lifecycle view. No assignment/held/assigned/closed states; U007 cannot obtain two active visits or spaces from vehicle registration count. |
| 8. Access history | Implement confirmed visit pagination and vehicle/time filters with correct UTC→Manila display; reset cursor on filter change. Keep attempted/denied/review data mock-only until its read contract exists. Focus: `lib/features/access_history/`. | Separate V007/V008 histories under one account. Vehicle/user scoping, cursor reset, timestamps and no other driver's history leakage on a co-authorized vehicle. |
| 9. Profile | Render authorized profile/account state, registered-vehicles link and logout; omit editing/enrollment/approvals and unsupported building claims. Focus: `lib/features/profile/`. | Read-only profile and secure logout. Navigation/back, null fields, logout token/cache/provider cleanup and no previous-user data after relogin. |
| 10. Mock API integration | Complete all repository methods using central synthetic fixtures; inject clock/session/faults/fake update stream. Reconnect/gaps always refetch snapshots, including no-frame reconnect; mark stale until complete. Focus: `lib/features/*/data/mock_*_repository.dart; app/providers.dart; core/network/update_stream.dart`. | Full no-network seven-screen demonstration. Login→U007 vehicles→each history→My Parking; outage/refusal/reconnect/duplicate/old-version and permission-bound mock reads. |
| 11. Approved backend integration | Inspect exact approved routes/DTOs and source evidence; map serializers separately from UI models. AUTH/SELF/HISTORY/ASSIGN/AVAIL/WS remain proposed/absent, P01/P02 gated; no guessed self route or code-to-UUID mapping. Require auth/privacy/TLS/secure storage and security clearance before API mode. Focus: `core/network/api_client.dart; feature data/api_*_repository.dart`. | Disabled-by-default replaceable real adapter and compatibility record. Synthetic provider/consumer and role/refusal tests after approval; no fallback to mock and no claims from health success. |
| 12. Testing and release | Run unit/provider/contract/widget suites, mock Android integration tests, layout/accessibility and mock APK build where tooling exists. Record SDK/device/commands, sanitized screenshots and blockers; review before distributing a build. Focus: `test/; integration_test/; README.md; config/local.example.json`. | Clean mock build/handoff package and source/dependency identifiers. T18/T19/T22–T24/T28; documented clean install/run/test, zero/one/many vehicle and stale/session checks; unrun live/device tests BLOCKED. |

Continue independent implementation when a real interface is blocked. Use replaceable local mocks and fake clocks now; enable actual FastAPI adapters only after inspecting implemented approved routes/DTOs, device/account scopes, authentication/privacy/TLS and applicable security clearance. Never invent live behavior. Report unavailable provider/device checks as BLOCKED, not as mock passes.

## Tests and verification

Unit/provider/contract tests cover DTO required/null/error/unknown enum handling, separate registration/projection decoding, auth expiry/logout, secure-store abstraction, repository mode injection, UTC-to-Asia/Manila display, zero/one/many vehicles and cursor reset on filter changes. Ensure mock protected reads/actions refuse unauthorized principals; UI tests alone do not prove server enforcement.

Widget tests exercise all seven screens, bottom navigation/back, U007 with V007/V008, vehicle history filters, empty/full/unknown/stale/offline/refused states and absence of forbidden actions. Mock integration tests cover login → registered vehicles → each vehicle's history → My Parking, logout/account change, outage and reconnect/refetch. Cover T18/T19/T22–T24/T28; real WS/provider checks stay BLOCKED.

After project initialization and dependency resolution, run `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter run --dart-define=DATA_SOURCE=mock` on an available Android emulator/device. Deliver mock-configured integration tests and record the exact Android invocation/device; build a mock Android APK when the SDK is available. Do not claim unavailable tool/device checks passed.

## Expected deliverables and completion report

Deliver working Flutter source, meaningful unit/provider/contract/widget/integration tests, synthetic fixtures, resolved `pubspec.lock`, safe config templates and README with tested SDK/JDK/Android versions and exact setup/run/test/build commands. Include sanitized screenshots, mock flow evidence, limitations, interface blockers and owner/backup placeholders for the team.

Finish with exact changed files, implemented screens/behaviors, actual command outcomes, mock startup command and remaining gated interfaces. Mark unrun live/device checks BLOCKED or NOT RUN; no live login/integration claim from mock results. Preserve guides and follow the canonical submission checklist.
