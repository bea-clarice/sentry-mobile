# AI team reading order

Start at [handoff](../00_START_HERE.md), then [contracts](../02_INTEGRATION_CONTRACTS.md) and [workflows](../05_INTEGRATION_WORKFLOWS.md).

- [Plate recognition guide](../../docs/PLATE_RECOGNITION_DEVELOPMENT.md) and [copy-paste starter prompt](../STARTER_PROMPTS/AI_LICENSE_PLATE_RECOGNITION_PROMPT.md): `ai_services/plate_recognition/`.
- [Face recognition guide](../../docs/FACE_RECOGNITION_DEVELOPMENT.md) and [copy-paste starter prompt](../STARTER_PROMPTS/AI_FACIAL_RECOGNITION_PROMPT.md): `ai_services/face_recognition/`.
- [Parking occupancy guide](../../docs/PARKING_OCCUPANCY_DEVELOPMENT.md) and [copy-paste starter prompt](../STARTER_PROMPTS/AI_PARKING_OCCUPANCY_PROMPT.md): `ai_services/parking_occupancy/`.

The guides remain canonical; copy an entire starter prompt into your coding assistant to inspect, implement and test the assigned module. Use synthetic inputs and mock ports; real observations/enrollment are gated. Population: 7 participants, 8 vehicles, 5 cars, 3 motorcycles; U007 has V007 and V008.

Implement with phase-by-phase tests: [plate's 10 phases](../../docs/PLATE_RECOGNITION_DEVELOPMENT.md#implementation-phases), [face's 11 phases](../../docs/FACE_RECOGNITION_DEVELOPMENT.md#implementation-phases) and [occupancy's 10 phases](../../docs/PARKING_OCCUPANCY_DEVELOPMENT.md#implementation-phases). Each phase identifies source files, a concrete output and acceptance checks; keep module-specific runbooks current and edit only your assigned service.

Face work includes [pipeline distinctions](../../docs/FACE_RECOGNITION_DEVELOPMENT.md#what-the-pipeline-does), [private dataset/session organization](../../docs/FACE_RECOGNITION_DEVELOPMENT.md#owner-controlled-private-dataset-layout), [manifest validation](../../docs/FACE_RECOGNITION_DEVELOPMENT.md#private-dataset-manifest-schema), controlled enrollment/withdrawal and a [candidate-only mock adapter](../../docs/FACE_RECOGNITION_DEVELOPMENT.md#replaceable-mock-adapter-implementation-seed). Begin with synthetic samples; do not populate real biometric data. U007 has one face identity for both cars. All AI outputs remain observations, never local authorization, assignment or passage confirmation. Use the [shared workflow acceptance matrix](../05_INTEGRATION_WORKFLOWS.md#workflow-acceptance-matrix) for interleaved/retry/uncertain/U007 scenarios.

QA found blocking AI scaffolds in the sibling implementation, not runnable packages. Replace placeholder manifests/entry points before installation/testing. Observation/task/template handlers remain absent; the gated participant resolver supplies no device scope or UUIDs. Target December 1–7, 2026; see the [source-backed readiness verdict](../06_API_STATUS_AND_BLOCKERS.md).
