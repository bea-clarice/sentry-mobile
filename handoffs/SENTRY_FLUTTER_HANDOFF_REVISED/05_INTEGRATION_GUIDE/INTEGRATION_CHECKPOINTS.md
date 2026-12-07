# Integration Checkpoints

> **DRAFT — PREPARATION ONLY · NOT FROZEN · NOT AUTHORIZED FOR DISTRIBUTION · SOURCE/MOCK ONLY.**
> Flutter consumer sign-offs: PENDING · WP2-EX-01: PROPOSED — NOT ADOPTED · Git: DEFERRED · No native PostgreSQL or deployment authorization.

Based on developer rules 14 (mock-first) and 15 (integration checkpoints: a contract gate and an actual FastAPI gate per module; a standalone video or screenshot alone never proves integration).

| Checkpoint | Exit evidence | Status |
|---|---|---|
| **CP-0 Mock mode complete** | All Rule 14 screens (mobile 6, desktop 8) in mock mode with loading/empty/offline/denied/error states; screenshots; `flutter analyze` clean | Teams can complete now |
| **CP-1 Dart consumer contract tests** | Fixture-driven tests for every consumed operation pass; raw `flutter test` output; checklist section A completed | Teams can complete now; **mandatory before CP-3** |
| **CP-2 Contract discrepancy review** | `CONTRACT_DISCREPANCIES.md` submitted (or "none found"); contract steward responds | Requires Owner/steward review |
| **CP-3 First Flutter integration checkpoint (FastAPI gate)** | Requests against an authorized backend; captured `request_id`s, server results and persisted effects | **BLOCKED**: no trusted runtime composition, native PostgreSQL verification or test environment is authorized; contract not frozen |
| **CP-4 Consumer sign-off** | Named Flutter Mobile/Desktop leads accept the contract in writing | **PENDING** (reviewer appointments pending; WP2-EX-01 PROPOSED — NOT ADOPTED) |
| **CP-5 Release/distribution** | Frozen contract hash, release manifest, Owner freeze and distribution decisions | **NOT AUTHORIZED** |

A team may report "mock-complete" and "contract-tested (consumer side)" at CP-0/CP-1. No team may report "integrated", "tested against backend" or "accepted" before CP-3/CP-4 evidence exists.
