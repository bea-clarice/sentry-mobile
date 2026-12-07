# Acceptance Criteria (team submissions)

> **DRAFT — PREPARATION ONLY · NOT FROZEN · NOT AUTHORIZED FOR DISTRIBUTION · SOURCE/MOCK ONLY.**
> Flutter consumer sign-offs: PENDING · WP2-EX-01: PROPOSED — NOT ADOPTED · Git: DEFERRED · No native PostgreSQL or deployment authorization.

These criteria judge a **mock-mode, consumer-side** submission. Meeting them does not mean backend integration, contract acceptance or deployment readiness. Reviewer appointments are PENDING; no acceptance is recorded by this package.

## 1. Both teams

| # | Criterion | Evidence |
|---|---|---|
| AC-01 | Project builds and runs in mock mode on the target platform with the recorded SDK | `ENVIRONMENT.md`, screenshots |
| AC-02 | `flutter analyze` reports no errors | raw output |
| AC-03 | Dart consumer contract tests exist for every consumed operation and pass | raw `flutter test` output; checklist A |
| AC-04 | Only the 16 documented operations are called; no invented endpoint, field or JSON | code review; `CONTRACT_DISCREPANCIES.md` |
| AC-05 | Planned features are visibly labelled and use only local placeholder data | screenshots; code review |
| AC-06 | Errors are handled by `error.code`; per-operation `503` rules; no automatic replay of state-changing calls | unit tests B |
| AC-07 | Tokens only in secure storage; no secrets in source/config; no sensitive logging | code review; log test |
| AC-08 | Single-flight refresh; session cleared after password change/reset and failed refresh | unit tests |
| AC-09 | Submission follows [SUBMISSION_INSTRUCTIONS.md](SUBMISSION_INSTRUCTIONS.md) with no build outputs, secrets or private data | folder inspection |
| AC-10 | Test results are reported honestly (NOT RUN where not executed) | checklist vs raw output |

## 2. Mobile-specific

| # | Criterion |
|---|---|
| AC-M1 | Six Rule 14 screens with loading/empty/offline/denied/error states |
| AC-M2 | Signed-out reset entry point labelled "Students only — Faculty/Staff: contact an administrator", with no role guessing from the identifier and no account-existence disclosure; signed-in Faculty/Staff screens show no reset entry point |
| AC-M3 | No administrator or guard code in the app |
| AC-M4 | Guard/administrator accounts redirected to the desktop app and signed out |

## 3. Desktop-specific

| # | Criterion |
|---|---|
| AC-D1 | Eight Rule 14 screens with loading/empty/offline/denied/review/error states |
| AC-D2 | Guard sessions cannot reach any administrator function (navigation and deep-link tests) |
| AC-D3 | All six administrator operations implemented in mock mode with correct `Idempotency-Key` reuse, receipts and delivery-label handling |
| AC-D4 | Reissue/recovery never automatic; `409` texts do not claim to know the registration state |
| AC-D5 | Signed-out reset and activation entry points labelled "Security Guards only", with no role guessing; the signed-in administrator shell has no reset or activation entry points; guards can complete both flows |
| AC-D6 | Mobile-role accounts redirected to the mobile app and signed out |

## 4. Outcomes

- **MOCK-COMPLETE** — all applicable criteria met with evidence.
- **MOCK-COMPLETE WITH ISSUES** — non-critical gaps listed in `KNOWN_ISSUES.md`.
- **RETURNED** — AC-03, AC-04, AC-07 or AC-D2 not met, or results misreported.

Integration acceptance (CP-3) and consumer sign-off (CP-4) are separate and currently blocked/pending; see [INTEGRATION_CHECKPOINTS.md](../05_INTEGRATION_GUIDE/INTEGRATION_CHECKPOINTS.md).
