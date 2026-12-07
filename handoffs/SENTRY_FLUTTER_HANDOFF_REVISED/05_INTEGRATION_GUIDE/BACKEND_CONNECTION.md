# Backend Connection

> **DRAFT — PREPARATION ONLY · NOT FROZEN · NOT AUTHORIZED FOR DISTRIBUTION · SOURCE/MOCK ONLY.**
> Flutter consumer sign-offs: PENDING · WP2-EX-01: PROPOSED — NOT ADOPTED · Git: DEFERRED · No native PostgreSQL or deployment authorization.

**No operational backend API is currently available.** The Phase 4 routes exist in backend source only (SOURCE/MOCK) and cannot be assumed to provide successful runtime authentication. This guide prepares the client side; it does not authorize connecting to any server, database or deployment.

## 1. Architecture

```text
Flutter Mobile (Android) ─┐
                          ├── HTTP(S) + JSON ──► FastAPI backend ──► PostgreSQL
Flutter Desktop (Windows) ┘                      (application server)   (accessed ONLY by FastAPI)
```

Flutter apps never connect to PostgreSQL, never hold database credentials and never call AI or hardware services directly.

## 2. Three modes

| Mode | `DATA_SOURCE` | What happens | Status |
|---|---|---|---|
| **MOCK MODE** | `mock` | Mock API classes return package fixtures; no network | **Use now** — the only mode for feature development |
| **LOCAL BACKEND DEVELOPMENT MODE** | `api` | App calls a FastAPI instance on the developer's machine or LAN | **Limited**: a running backend answers `503 SERVICE_UNAVAILABLE` to every well-formed Phase 4 request (no trusted runtime composition authorized). Only useful to prove `503` handling and connectivity. Running the backend requires private settings and separate authorization; this package grants neither |
| **FUTURE OPERATIONAL DEPLOYMENT** | `api` | App calls an approved HTTPS backend | **NOT AUTHORIZED** — no host, certificate, accounts or approval exist |

## 3. What a local backend would currently show

| Request | Response |
|---|---|
| Well-formed request to any of the 16 operations | `503 SERVICE_UNAVAILABLE` |
| Body that is not valid JSON | `422 VALIDATION_ERROR` |
| Unknown path | `404 RESOURCE_NOT_FOUND` |
| Unsupported method | `405 METHOD_NOT_ALLOWED` |

The backend source also has `GET /health/live` (process liveness, no authentication). It is **not** a Phase 4 contract operation; if a team lead is authorized to run a local backend it may be used only as a connectivity check.

## 4. Rules

- Do not invent API host addresses. The only addresses in the scaffold are loopback (`127.0.0.1:8000`) and a non-resolvable placeholder (`backend.example.invalid`).
- Do not initiate PostgreSQL access or runtime integration.
- Do not ship any mock fallback that grants access when real networking fails.
- Configuration details: [ENVIRONMENT_CONFIGURATION.md](ENVIRONMENT_CONFIGURATION.md). Checkpoints: [INTEGRATION_CHECKPOINTS.md](INTEGRATION_CHECKPOINTS.md).

## 5. Mock mode safety (Rule 14)

**Rule 14 — Mock-first development** (developer rulebook, quoted exactly for the Flutter-relevant sentences):

> Every team provides a mock mode by Day 10, sharing the proposed/approved contract fixtures. Mobile must render all six screens; desktop all eight, including loading/empty/offline/denied/review states, without a camera. […] Use `DATA_SOURCE=mock|api` for Flutter and `BACKEND_MODE=mock|real` for adapters as proposed flags. Mock authorization endpoints must be disabled in demo mode. Do not ship a mock fallback that grants permission when real networking fails.

Related rulebook text: the `demo` configuration profile requires "Mock routes disabled, debug off, restricted CORS, rotated secrets, backups, supervised gate, no test resets" (section 10.2), and the Flutter integration step says "retain explicit mock development mode only". `DATA_SOURCE=mock|api` is a **proposed** flag: the scaffold's example files set it (`mock` in `config/local.example.json`, `api` in `config/demo.example.json`), but no loading code or switch exists yet.

| Question | Answer |
|---|---|
| When may mock mode be used? | Feature development, unit/widget/contract tests, and Rule 14 screen-state demonstrations clearly presented as mock. It is the only mode with working flows today. |
| When must it be disabled? | In any build or run using the `demo` profile (`config/demo.example.json`, `DATA_SOURCE=api`); in any build presented as connected to the SENTRY backend; for integration-checkpoint evidence (Rule 15: integration is not shown by UI screenshots or video alone); and in release builds given to users. |
| Why must mock results never be mistaken for backend results? | Fixtures are synthetic. Error fixtures are illustrative, not captured from a running backend. A mock sign-in returns the synthetic token pair from `success/login.200.json`, which the backend does not recognise. A mock `202` creates no account, registration or email, and a mock Faculty/Staff sign-in does not mean Faculty/Staff authentication works (it fails closed). |
| How must the app fail closed when real services are unavailable? | In API mode, a transport error, timeout, `503`, `401` on refresh, or a body that is not a valid envelope ends in an error, unavailable or signed-out state. Never substitute fixture data, never treat a timeout as success or permission, never keep a session on tokens the backend did not issue, and never automatically replay a state-changing call (see [ERROR_HANDLING.md](../01_SHARED_API_CONTRACT/ERROR_HANDLING.md)). |

**Preventing mock authentication in demo/API mode — PROPOSED controls** (none exists yet; each is a suggestion until implemented and tested by the team):

1. Read `DATA_SOURCE` once at startup from the `--dart-define-from-file` value and choose either the mock or the HTTP implementation behind one interface. No code path falls back from HTTP to mock.
2. Treat a missing or unknown `DATA_SOURCE` as a startup configuration error rather than silently defaulting to `mock`.
3. While `DATA_SOURCE=mock`, show a persistent "MOCK MODE — not connected" banner on every screen, including sign-in.
4. Clear stored tokens whenever the data source changes, so a mock-issued token is never sent in API mode.
5. Add tests proving that with `DATA_SOURCE=api` a transport failure produces an error state and loads no fixture, and that a demo-profile configuration never selects the mock implementation.

With no operational backend authorized, a demo-profile build correctly shows `503`/unavailable states. That is expected behaviour, not a reason to switch mock mode on.
