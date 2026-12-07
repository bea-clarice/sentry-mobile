# SENTRY starter prompt: AI facial recognition

Copy this entire file into Codex or another AI coding assistant with the documentation package and the existing implementation checkout available.

You are implementing SENTRY's facial recognition module. Inspect existing code, implement actual features and meaningful tests, and deliver a reproducible synthetic mock run. Do not stop at a plan, documentation, pseudocode or another blocking scaffold.

## Inspect the workspace and authoritative sources

Locate the documentation package and the owner's existing implementation checkout. In this delivery they are separate siblings; the implementation is `AI_Campus_Parking_System/`. Your assigned home is **`ai_services/face_recognition/` relative to that implementation root**. Read applicable `AGENTS.md`, local instructions, source, configuration, manifests, tests and current team changes before editing. Preserve working code and folder structure. Do not create an implementation in the documentation package, rename the root or create a second service. If the existing checkout is absent or unwritable, report the precise source/access blocker and request it.

Read these files; links resolve from this starter file:

- [Canonical face development guide](../../docs/FACE_RECOGNITION_DEVELOPMENT.md).
- [Shared developer rules and event definitions](../../docs/DEVELOPER_RULES_AND_INTEGRATION.md).
- [Master project structure and ownership](../../docs/MASTER_PROJECT_STRUCTURE.md).
- [System configuration and synthetic UUID mapping](../01_SYSTEM_OVERVIEW.md).
- [Integration contract register](../02_INTEGRATION_CONTRACTS.md) and [API status/blockers](../06_API_STATUS_AND_BLOCKERS.md).
- [Coding standards](../03_CODING_STANDARDS.md), [workflows](../05_INTEGRATION_WORKFLOWS.md) and [testing/submission](../04_TESTING_AND_SUBMISSION.md).

This prompt starts implementation, not another architecture or contract authority. Approved machine-readable contracts govern wire formats, shared rules govern invariants, the blueprint governs paths and the canonical guide governs local behavior. Inspect existing contracts read-only; raise conflicts for coordinated review instead of inventing routes, enrollment DTOs or shared schemas.

## Preserve configuration, privacy and interface status

Preserve **7 participants, 8 vehicles, 5 cars, 3 motorcycles**. Cars: U001/V001, U003/V003, U005/V005, U007/V007 and U007/V008. Motorcycles: U002/V002, U004/V004 and U006/V006. **U007 owns V007 and V008**, one identity with separate vehicle histories. Use the central synthetic UUID mapping; U007 is a label, not a user/template UUID. Preserve many-to-many authorization and sequential U007 visits: current constraints permit only one active registered visit and one live assignment per user.

Seven registered participants are only potential biometric participants; registration is not consent, enrollment or training permission. Use synthetic vectors/frames first; any sample imagery requires verified rights and permitted usage before an offline study. Do not read, generate or commit real participant records, facial media, templates/embeddings, identity mappings, credentials or consent forms. No real enrollment, capture or training, private API probing, device action or deployment is authorized. Simulate restricted cache access/versioning/revocation without accessing biometric records. Do not establish retention intervals yourself; privacy approval and owner operations govern them.

Keep these classifications explicit and recheck current evidence before connection:

- `IMPLEMENTED_AND_AVAILABLE`: `GET /health/live` and `GET /health/ready`, Phase 1 monitoring only; runtime availability is untested.
- `IMPLEMENTED_BUT_GATED`: six participant operations, closed by authentication/privacy gates. Their registration DTOs contain codes, no user/template UUIDs, roles or admission result; they cannot supply a face-task/template adapter. AI/device roles cannot use participant lookup.
- `PROPOSED_PENDING_APPROVAL`, handlers `NOT_IMPLEMENTED`: TASK, FACE, ATTEMPT, authorization/passage and other business/WS interfaces. Enrollment/template distribution DTOs are unresolved. Reuse **CANDIDATE-2026-10-30.2** and existing event definitions for mocks; wire `1.0.0` is provisional. No shared network mock is delivered.

Implement injected in-process mocks with explicit `BACKEND_MODE=mock` and no server/database requirement. Real task/template/observation adapters must refuse startup until implemented approved contracts and device/auth/privacy controls exist. SEC-01/SEC-02 database hardening is separate from the missing application authentication/privacy bridge. Do not bypass either, edit `backend/` or `database/`, change shared contracts/security restrictions, or touch Phase 4 operations. FastAPI alone validates identity/vehicle authorization; no direct PostgreSQL access.

## Module architecture and required functionality

- Keep the canonical `src/face_recognition/` responsibilities: capture, detection/quality, alignment, embeddings, templates, matching, typed events and backend client. Inject detector/embedder, task/template ports, observation sink and clock. Ordinary tests need no weights, GPU, camera or real face gallery.
- Implement Python/OpenCV detection/landmark alignment and a reviewed pretrained ArcFace-compatible embedding adapter with CPU support. Record code/weight licenses, checksum, preprocessing, vector dimension/normalization/metric and model/policy versions. Missing weights must be explicit, never replaced with fabricated real-inference results.
- Implement compatible template validation, quality-based aggregation and cosine matching with configurable unknown/uncertain/matched thresholds and candidate separation. Similarity is evidence, not probability or authorization. Reject incompatible model/cache dimensions or versions.
- Handle no face, multiple faces, poor quality, unknown and near ties explicitly. Non-matched results have null user/template IDs according to the shared FACE schema. Never select an arbitrary face or invent identity to complete a demo.
- Recognize only on assigned **entry** tasks for cars and motorcycles. Bind result to the exact plate/RFID `trigger_event_id`, correlation, registered device, gate, lane and deadline. Both exits omit face recognition. Reconnecting capture clears subject state and requires a valid fresh task.
- Model synthetic template access, version invalidation and withdrawal/revocation behind a port. Enrollment preparation may validate synthetic artifacts; no official user creation, guessed enrollment endpoint, HTTP embedding upload or biometric output to Flutter.
- Serialize FACE with shared sections 5–7; send no images/embeddings. Implement bounded exact-ID/body/time retries and receipt accounting. Backend verifies template association, active status and the specific vehicle authorization. A receipt or match cannot open a gate or create a visit.

## File plan, dataset organization and ownership

Implement only inside `ai_services/face_recognition/`; do not edit backend/database, another team, shared schemas or Phase 4 files. Keep the established `src/face_recognition/` namespace and existing public imports. Map the capture/detection/alignment/preprocessing/embeddings/matching/enrollment/evaluation/events/API/utils responsibilities to these modules; do not create a second top-level source tree.

```text
ai_services/face_recognition/
  pyproject.toml
  requirements.lock                 # Optional requirements.txt only includes this lock
  README.md
  .env.example
  configs/{entry.example,model,cameras,preprocessing,recognition_policy}.yaml
  src/face_recognition/
    {__init__,__main__,capture,inference,detection,alignment,preprocessing}.py
    {embeddings,templates,matching,enrollment,evaluation}.py
    {events,backend_client,outbox,utils}.py
  scripts/{prepare_dataset,validate_dataset,enroll_faces,evaluate_model,run_recognition}.py
  tests/{unit,contract,integration,fixtures}/
  models/{README.md,manifest.example.json}
  datasets/README.md                 # Pointer/policy only
  outputs/README.md
  docs/{DATASET_GUIDE,ENROLLMENT_WORKFLOW,RECOGNITION_PIPELINE,API_INTEGRATION,TESTING_GUIDE}.md
```

Preserve existing script/config entry points as thin wrappers or mapped configuration where needed. Module runbooks document actual commands/results and reference the canonical guide; they cannot redefine integration contracts.

The separate owner-controlled private layout is a logical example, **not a Git directory or authorization to capture data**:

```text
<APPROVED_PRIVATE_DATA_ROOT>/face_recognition/
  raw/
    U001/{session_001,session_002}/{001.jpg,002.jpg}
    U002/session_001/
    U003/session_001/
    U004/session_001/
    U005/session_001/
    U006/session_001/
    U007/session_001/
  processed/{aligned,rejected}/
  enrollment/templates/
  evaluation/{known,unknown,challenging_conditions}/
  manifests/{dataset_manifest.private,enrollment_manifest.private}.json
  reports/
```

Use neutral image names and stable user codes, not names. Implement the canonical guide's [private manifest schema](../../docs/FACE_RECOGNITION_DEVELOPMENT.md#private-dataset-manifest-schema): image ID, user code (null for unknown samples), capture session/time/conditions, relative path/hash, processing status, split, provenance, opaque approval reference and approved usage scope. Validate path containment and hashes in addition to JSON structure. Private enrollment metadata links codes to **approved official UUIDs**, model/template versions and source image IDs. Do not derive official UUIDs from display codes or publish identity mappings. U007 has one face identity, not a V007 and V008 gallery.

Assign whole capture sessions before preprocessing; crops/augmentations inherit their split. Keep enrollment, calibration and final evaluation disjoint, and final unknown subjects separate from calibration unknowns. No automatic participant collection or training. Start with generated vectors/frames; use sample imagery only with verified rights and permitted usage. Real capture/enrollment/training each needs its own consent/access approval. Restrict encrypted storage/keys/ACLs; protect raw, aligned, rejected, embeddings, templates and reports outside Git/shared artifacts. On withdrawal block access, invalidate every cache/version and delete under approved retention policy; owner operations handles backups/deletion ledgers, never this module's recovery tooling.

## Processing sequence to implement

1. Consume the exact backend-assigned entry task after its plate/RFID trigger; capture timestamped frames for that lane/subject.
2. Detect faces/landmarks, count faces, reject poor quality and ambiguous subject binding.
3. Align and preprocess exactly as the selected model requires; generate/validate the embedding.
4. Compare against compatible permitted templates; rank distinct users and calibrate similarity plus ambiguity margin on held-out sessions.
5. Emit matched candidate UUIDs or unknown/uncertain/no-face/multiple-faces with null candidate IDs, using the existing FACE fields.
6. Submit the exact correlation/trigger/device-bound observation. FastAPI resolves official identity/template and vehicle authorization, then decides allowed/denied/review.
7. Desktop shows the backend decision. Optional claimed gate action and independently confirmed passage remain separate; only the backend commits visits/assignments.

Detection, alignment, embedding, identification, backend identity verification, access authorization and physical entry confirmation are distinct processes. A face match never grants access. Both exits omit face tasks. Descriptive model name/checksum belongs in the manifest; wire fields remain `model_version`, `threshold_config_version`, `producer_id` (device identity), `occurred_at` (UTC capture time) and `similarity_score`, without invented aliases.

## Development phases

Follow all eleven phases in the canonical guide in order. Add tests and update the five module runbooks/README in every phase; finish each with working output or precise blocked evidence. Refer to the guide's [API mapping and mock adapter seed](../../docs/FACE_RECOGNITION_DEVELOPMENT.md#exact-current-api-status-and-adapter-mapping); implement that candidate-only in-process behavior in the assigned module, not a new backend.

| Phase | Implement / expected source | Deliverable and acceptance tests |
|---|---|---|
| 1. Environment setup | Inspect code first; resolve CPU Python/OpenCV/detector/ArcFace-compatible runtime/test dependencies; record code and weight rights/checksums, input transform and optional GPU support. Files: package/locks, model manifest, safe configs and __main__.py. | Clean reproducible environment; --help/mock startup works without camera/weights/network; missing model/config or unapproved real mode fails explicitly. |
| 2. Dataset collection and organization | Implement prepare_dataset.py and private manifests/session splits, synthetic data first. Document later approved angles/lighting/quality/capture region and custodian access/deletion process. | Structured synthetic dataset pipeline; reject path escape, duplicate IDs, missing usage scope/mapping and cross-session leakage; one U007 identity. |
| 3. Validation and preprocessing | Implement validate_dataset.py, detection.py/inference.py, alignment.py and preprocessing.py with format/corruption/size checks, count/blur/quality, model-specific transform and private rejection reasons. | Reproducible preprocessing; corrupt/no/multiple/poor-face and geometry/color/scale tests; no silent largest-face selection or split-crossing derivative. |
| 4. Embedding generation | Implement embeddings.py with reviewed pretrained model, dimension/finiteness/nonzero norm/normalization checks and model/preprocessing metadata. | Working injected fake/real model port; failed or incompatible generation cannot create a template; ordinary tests need no downloads. |
| 5. Controlled enrollment | Implement enrollment.py/templates.py and enroll_faces.py; verify purpose, official mapping and allowed samples; stage metadata through replaceable EnrollmentPort, version re-enrollment and withdrawal. | Synthetic controlled enrollment, duplicate/unauthorized refusal and cache invalidation/restart tests. Actual backend template registration remains blocked; no invented endpoint or direct DB. |
| 6. Identification and matching | Implement matching.py and recognition_policy.yaml; cosine ranking by distinct user, reject/accept bands, runner-up margin and quality/consistency. Calibrate then freeze policy on separate sessions. | Candidate system; threshold/tie/unknown/empty-gallery/multiple-templates-per-user tests. Non-matches have null identity/template; similarity is not probability. |
| 7. Real-time camera recognition | Implement capture.py/application loop and run_recognition.py over synthetic video, task deadlines, bounded frame buffers, multi-frame consensus and one-event-per-task debounce. | Camera-style mock demo; disconnect/reconnect/repeated task/interleaved lane tests, no stale latest-face reuse. Actual camera work separately gated. |
| 8. FastAPI adapter integration | Implement backend_client.py/events.py/outbox.py with TASK/FACE/HEARTBEAT mocks, exact field/schema validation, scoped producer, fake clock, receipts and bounded original-ID/body/UTC retry. | Candidate mock adapter; 202 vs decision separation, 200 replay, altered-body 409, 410 expiry, wrong scope and timeout-after-acceptance tests. Real HTTPS adapter stays disabled pending implemented approved contracts/auth/privacy. |
| 9. Cross-module integration | Add integration fixtures/tests: car plate+face, motorcycle RFID+face, sequential U007/V007 then V008, vehicle/RFID mismatch, unknown/ambiguous and simultaneous lanes. Independent fake passage is a separate test step. | End-to-end mock scenarios; exact trigger/correlation isolation, no face on exits, no overlapping U007 visit, no permission/visit from receipt/match. No cross-team source edits. |
| 10. Evaluation and optimization | Implement evaluation.py/evaluate_model.py: freeze splits/model/policy, measure identification vs pairwise errors, false accepts/rejects, unknown rejection/ambiguity and stage/end-to-end latency on named hardware/conditions. | Denominators/provenance/limitations report; no tuning on final set, no biometric-accuracy claim from vectors and no untested liveness/spoof claim; rerun affected checks after optimization. |
| 11. Final integration and handoff | Demonstrate clean install, validation, synthetic enrollment, task recognition/retry/revocation and both U007 cars. Finish module runbooks, safe config/model instructions, test evidence and blocker owners. | Reproducible integration-ready mock module; real provider/enrollment/camera/gate checks are separately approved and BLOCKED until implemented. No deployment implied. |

Continue local implementation when real interfaces are blocked. Inspect actual router/Pydantic source and canonical schema approval before any future real switch; keep code-only participant registration DTOs separate from FACE UUIDs. Report working features, actual commands/results and unresolved mapping/template/auth/device/provider blockers honestly.

## Tests and verification

Unit tests cover alignment geometry, quality rejection, embedding dimension/normalization, model/cache mismatch, aggregation, threshold boundaries and unknown/near-tied/no-face/multiple-face results. Mock contract tests cover required/null fields, exact trigger/correlation, wrong device/lane, expired tasks, two interleaved tasks, duplicate delivery, changed-body conflicts, bounded outages and revoked/inaccessible cache.

Exercise seven synthetic identities, plate/face and RFID/face mismatch, U007 matched for separate V007 and V008 triggers and no face task on either exit. Assert no identity leak on unknown, no authorization/actuation and no stale cache use. Cover shared T01/T02/T04/T05/T22/T26/T27/T29/T32; mock backend assertions are simulations, not an alternate backend.

After a valid package/lock exists, install in the module environment and run `python -m pytest tests`, `python -m face_recognition --help` and `python -m face_recognition --config configs/entry.example.yaml --backend-mode mock`. Implement/document the synthetic input selection required by that CLI. Record exact commands/outcomes; missing tools/artifacts are BLOCKED or NOT RUN. Report false accepts/rejects, unknown handling and latency only with denominators and evaluation provenance. Synthetic-vector success is code evidence, not biometric accuracy or spoof resistance.

## Expected deliverables and completion report

Deliver working source, meaningful unit/contract/mock tests, synthetic fixtures, manifest/resolved lock, empty-secret config, model/license/preprocessing manifest and README with clean setup/run/test commands. Include a deterministic no-network entry demonstration, synthetic cache/revocation evidence, limitations and owner/backup placeholders for the team.

Finish with exact changed files, implemented features, actual test results, mock startup command, missing model/toolchain artifacts and explicit real enrollment/template/API blockers. Mark unrun live checks BLOCKED and follow canonical submission requirements. Do not duplicate/replace guides or claim live recognition, consent or completed access from mocked results.
