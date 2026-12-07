# SENTRY coding and integration standards

Read the [shared rulebook](../docs/DEVELOPER_RULES_AND_INTEGRATION.md) for mandatory invariants and [blueprint](../docs/MASTER_PROJECT_STRUCTURE.md) for ownership. Configuration: 7 participants, 8 vehicles, 5 cars, 3 motorcycles; U007 has V007 and V008. All seven teams use FastAPI/PostgreSQL as the single authority.

## Local implementation

- Python uses `snake_case`, typed boundaries and separate environments per service; Dart files use `snake_case`, classes `PascalCase`, properties `lowerCamelCase`. Firmware isolates transport, scan state and output drivers.
- Preserve the Flutter shared HTTP/API client in `lib/core/network/` and Riverpod dependency injection; feature repositories do not create independent networking/auth systems. Do not introduce a new shared package/directory without a reviewed need.
- Define domain ports separately from serializers/transport: mock and real implementations expose the same behavior. Real adapters must map the approved DTO, never rewrite the provisional mock fields into an assumed participant DTO.
- Select mock or real mode explicitly at startup. Missing approval/configuration refuses real mode. Network errors cannot silently select mock success. Firmware's simulated output driver never becomes a physical driver through networking recovery.
- Lock tested dependencies; record OS/runtime/model/board versions and licenses. Old SDK targets are historical suggestions until clean-install/build evidence and current owner locks are available.

## Interface correctness

Use stable UUIDs and separate readable codes. Preserve `event_id`, exact retry body and original UTC `occurred_at`; log separate trusted server `received_at` where supplied. All interchange timestamps use RFC 3339 UTC `Z`; applications display Asia/Manila without changing stored values.

Gate events bind to one backend-issued correlation UUID, registered device, gate/lane/direction, and triggering plate/RFID event. Never associate by latest face or nearest timestamp. Camera reconnect and new subjects require a new capture attempt. Event types/fields come from the single [candidate register](02_INTEGRATION_CONTRACTS.md) until approved contracts are provided. Occupancy and heartbeat correlation is null.

Validate required/optional/null values, unknown fields, finite confidence ranges, enums and timezone-aware timestamps. Domain denial is separate from HTTP authentication failure and transport receipt. State transitions cannot skip separate passage confirmation. Duplicate events or reordered notifications produce no duplicate effects; stale authorization is never revived.

## Failure and configuration

Use bounded timeout/backoff with jitter and queue limits. Candidate event retry rules are in rulebook sections 5–6. Actual participant codes/DTOs are source-verified in the central register: AUTHENTICATION_REQUIRED/ACCESS_DENIED are different from the candidate UNAUTHORIZED/FORBIDDEN names, and participant maintenance has no event/Idempotency-Key receipt protocol. Do not automatically replay maintenance after an uncertain response. Stop on permission/validation/conflict errors; no delayed gate-opening commands in a queue.

The exact source role is `administrator`; “Admin” is a UI label. Keep actual registration `vehicles`/code-only DTOs separate from proposed UUID-bearing `authorized_vehicles` projections. Current registered visit/assignment indexes permit only one live visit/assignment per user. Mock U007's cars sequentially. Current compatibility is exclusively car-only/motorcycle-only; a legacy DB allowance for mixed is not consumer permission. SEC-01/SEC-02 database hardening and the separate missing application auth/privacy bridge remain distinct prerequisites.

Safe templates have empty secrets. Only backend receives `DATABASE_URL`. Device/API credentials, Wi-Fi passwords, tokens, real plates, RFID credentials, faces/embeddings and signed consent forms stay outside Git, LFS, PRs, screenshots and CI artifacts. App compile-time defines are public configuration; runtime tokens require platform secure storage. Redact structured logs while preserving safe event/correlation/request IDs and error codes.

## Collaboration and submission

Use one owner per blueprint path, feature branches, reviewed PRs and protected `main` in the eventual implementation repository. No `.git` or CI exists in this supplied copy; these are required team practices, not configured protections. Do not modify backend/database, authentication, existing API contracts or Phase 4 operations as part of this handoff.

Contract changes require backend + contract steward + affected teams; data handling requires privacy review. Include compatibility/rollback implications. Schema/migration changes remain backend-owned. CI should run relevant formatting/static checks, meaningful unit tests, synthetic producer/consumer contract tests and sanitized artifact/link checks. Model downloads and private datasets do not belong in ordinary CI.

Every handoff states the commit, contract candidate/approval version, exact tested commands, fixture version, mock/physical scope, limitations, owner/backup and unresolved blockers. [Submission procedure and evidence](04_TESTING_AND_SUBMISSION.md) applies to each module. A review checkbox without evidence is incomplete.
