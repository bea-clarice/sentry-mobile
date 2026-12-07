# Submission Instructions (folder-based)

> **DRAFT — PREPARATION ONLY · NOT FROZEN · NOT AUTHORIZED FOR DISTRIBUTION · SOURCE/MOCK ONLY.**
> Flutter consumer sign-offs: PENDING · WP2-EX-01: PROPOSED — NOT ADOPTED · Git: DEFERRED · No native PostgreSQL or deployment authorization.

Git is **not** a prerequisite (Git setup is DEFERRED). Submit a folder, zipped, through the shared drive location the project owner designates. Submitting work is not contract acceptance and creates no sign-off.

## 1. Folder layout

```text
SENTRY_<MOBILE|DESKTOP>_SUBMISSION_<YYYY-MM-DD>_<NN>/
  README.md                    # what this is, how to set up, run and test (see section 2)
  source/                      # the Flutter project, cleaned (see section 3)
  ENVIRONMENT.md               # flutter --version, flutter doctor -v, OS, IDE, dependency notes
  TEST_RESULTS/
    flutter_analyze.txt        # raw output
    flutter_test.txt           # raw output, --reporter expanded
    SUMMARY.md                 # date/time (Asia/Manila), counts: total/passed/failed/skipped
  SCREENSHOTS/                 # one image per screen state and per workflow; short demo video optional
  CHECKLIST.md                 # completed MOBILE_ or DESKTOP_TESTING_CHECKLIST (PASS/FAIL/NOT RUN)
  KNOWN_ISSUES.md              # failing/skipped tests, bugs, incomplete items
  DESIGN_CHANGES.md            # differences from the agreed design and why
  CONTRACT_DISCREPANCIES.md    # any disagreement between openapi.yaml, docs and fixtures ("None found" if none)
  SHA256SUMS.txt               # optional: hashes of the files above
```

`<NN>` is a sequence number (`01`, `02`, …) so later submissions never overwrite earlier ones.

## 2. README contents

Team, app, roles covered; Flutter/Dart versions; setup steps; how to run in mock mode (`flutter run -d windows --dart-define-from-file=config/local.json` or the Android equivalent); how to run tests; configuration keys used; architecture summary; dependencies added (name, version, reason); which features are CONTRACT vs PLANNED prototypes.

## 3. Must NOT be included

- Secrets of any kind: `.env` files with values, API keys, SMTP credentials, signing keys/keystores, tokens, passwords, certificates.
- Generated build outputs: `build/`, `.dart_tool/`, `.flutter-plugins`, `.flutter-plugins-dependencies`, `windows/flutter/ephemeral/`, `android/.gradle/`, `android/app/build/`, `*.apk`, `*.aab`, `*.exe`, IDE caches (`.idea/`, `.vs/`).
- Private data: real names, student/employee IDs, emails, phone numbers, plates, photos or face images, RFID values, database dumps.
- Personal configuration: `config/local.json` containing a LAN address, machine-specific paths.
- Copies of the SENTRY backend, database or other teams' code.

Keep `pubspec.yaml` and `pubspec.lock` (dependency evidence).

## 4. Contract discrepancy format

| # | File and location | What the package says | What you observed | Impact | Suggested resolution |
|---|---|---|---|---|---|

Do not change the contract or fixtures yourself.

## 5. Before you upload

1. Run `flutter analyze` and `flutter test`; save raw outputs.
2. Delete build outputs from the copy you submit (never from someone else's machine or shared folders).
3. Search the submission for `token`, `password`, `secret`, `@` addresses and IP addresses; remove anything real.
4. Zip the folder keeping the root folder name; upload; record the zip's SHA-256 in your message if possible.
