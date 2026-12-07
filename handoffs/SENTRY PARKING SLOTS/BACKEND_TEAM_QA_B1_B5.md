# Backend Integration Q&A — Campus Lot B (`B1–B5`, Focus Areas `B2, B3, B4`)

> **Scope Summary:** Campus parking sensors cover **Lot `B` sub-areas `B1–B5`** (`lot_code: "B"`). Active calibration and engineering coverage center on **`B2`, `B3`, and `B4`** (`B2` (22 bays), `B3` (20 bays provisional), and `B4` (27 bays) are active across **69 total bays**; `B1` and `B5` are planned). Lots `A`, `C`, and `D` are outside this service scope.
>
> **Architecture Alignment:** Backend HTTP `POST` occupancy messages are driven directly from our 4-model fusion CSV (`area,slot_id,zone,compatibility,space_id,initial_state,model_1,model_2,model_3,model_4,mean,final_state,final_id,backend_display_code`). A lightweight continuous change-monitor suppresses occupancy `POST`s when there is no significant vehicle change (sending only `60s` heartbeats) and dispatches **at least 2 updated full final-state payloads per minute** (`<= 30s` cadence across active cameras) during high-change activity.

---

## 1. Slots per Lot (`B1–B5` vs. Active `B2, B3, B4`) & Slot-ID Mapping

### Campus Coverage Overview

All vision-monitored spaces in this rollout belong to campus **Lot `B` (`lot_code: "B"`)**, partitioned operationally into five zones **`B1–B5`**:

| Sub-Area | Campus Group | Status | Calibrated Slot Count | Producer / `device_id` | Polygon & Camera Configs |
|---|---|---|---|---|---|
| **`B2`** | `B1–B5` | **Calibrated & Active** | **22** (`L1–L11`, `R1–R11`) | `occupancy-area-b2-01` | [`area_b2.json`](../configs/polygons/area_b2.json) / [`area_b2.yaml`](../configs/cameras/area_b2.yaml) |
| **`B3`** | `B1–B5` | **Calibrated (Provisional)** | **20** (`L1–L9`, `R1–R10` PWD, `C1`) | `occupancy-area-b3-01` | [`area_b3.json`](../configs/polygons/area_b3.json) / [`area_b3.yaml`](../configs/cameras/area_b3.yaml) |
| **`B4`** | `B1–B5` | **Calibrated & Active** | **27** (`L1–L8`, `R1–R10`, `MB1–MB9`) | `occupancy-area-b4-01` | [`area_b4.json`](../configs/polygons/area_b4.json) / [`area_b4.yaml`](../configs/cameras/area_b4.yaml) |
| **`B1`, `B5`** | `B1–B5` | **Planned Expansion** | TBD | `occupancy-area-b1-01`, `occupancy-area-b5-01` | Planned |
| `A`, `C`, `D` | Outside scope | Not covered by this service | — | — | — |

### Do You Need a Mapping for Backend `B-P7AB12CD34` Names?

**Yes — a mapping table is required.**

- Inside the AI service and CSV output (`lot_b2_b4_occupancy.csv`), slots are identified human-readably by **`(area, slot_id)`** — for example `("B2", "L1")` or `("B4", "MB1")`. Note that `"L1"` appears in both `B2` and `B4`, so `area` is always required as part of the natural key.
- Over HTTP (`CANDIDATE-2026-10-30.2`), `data.space_id` carries a UUID string read from each polygon config. Today our configs use deterministic provisional UUIDs (`30000000-0000-4000-8000-000000000101`..`0122` for `B2`, `30000000-0000-4000-8000-000000000301`..`0320` for `B3`, and `30000000-0000-4000-8000-000000000201`..`0227` for `B4`) alongside `lot_code: "B"`.
- **Zero-code swap:** Once the backend generates its canonical slot records (your `B-P...` display codes and database UUIDs), share the `(area, slot_id) -> (space_id UUID, backend_code)` seed mapping and we will update `space_id` directly in `configs/polygons/area_b*.json` without changing any pipeline code.

### Complete Active Slot Inventory — Lot `B2` (22), Lot `B3` (20) & Lot `B4` (27) = 69 Bays

Built directly from `outputs/lots_b2_b4/lot_b2_occupancy.csv` (**21/22** occupied), `outputs/lots_b2_b4/lot_b3_occupancy.csv` (**19/20** occupied, `R10` PWD empty), `outputs/lots_b2_b4/lot_b4_occupancy.csv` (**27/27** occupied), and combined `outputs/lots_b2_b4/lot_b2_b3_b4_occupancy.csv` (**67/69** occupied, **97.1%**), joined with [`area_b2.json`](../configs/polygons/area_b2.json), [`area_b3.json`](../configs/polygons/area_b3.json), and [`area_b4.json`](../configs/polygons/area_b4.json). *(See [`LOT_B3_KNOWLEDGE.md`](LOT_B3_KNOWLEDGE.md) for B3 informal aisle zones `A1–A3` and PWD `R10` details.)*

<details>

<summary>Expand full 127-slot SENTRY CSV-backed mapping table (Area B1: 50, Area B2: 27, Area B3: 23, Area B4: 27)</summary>

#### Area B1 — College of Engineering Technology (`camera_id: cam-area-b1-01`, `producer_id: occupancy-area-b1-01`, `50` SENTRY bays)

| Area | `slot_id` | Zone | `compatibility` | Provisional `space_id` (`CANDIDATE-2026-10-30.2`) | `initial_state` | `model_1` | `model_2` | `model_3` | `model_4` | `mean` | `final_state` | `final_id` | Backend Display Code |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `B1` | `L1` | `left` | `car_only` | `30000000-0000-4000-8000-000000000001` | `available` | `0.1966` | `0.2246` | `0.0000` | `0.2106` | `0.1362` | `available` | `0` | TBD (B-P...) |
| `B1` | `L2` | `left` | `car_only` | `30000000-0000-4000-8000-000000000002` | `available` | `0.2389` | `0.2731` | `0.0000` | `0.2560` | `0.1655` | `available` | `0` | TBD (B-P...) |
| `B1` | `L3` | `left` | `car_only` | `30000000-0000-4000-8000-000000000003` | `available` | `0.2463` | `0.2814` | `0.0000` | `0.2638` | `0.1706` | `available` | `0` | TBD (B-P...) |
| `B1` | `L4` | `left` | `car_only` | `30000000-0000-4000-8000-000000000004` | `available` | `0.2498` | `0.2855` | `0.0000` | `0.2676` | `0.1731` | `available` | `0` | TBD (B-P...) |
| `B1` | `L5` | `left` | `car_only` | `30000000-0000-4000-8000-000000000005` | `occupied` | `0.9108` | `0.9432` | `0.4447` | `0.7501` | `0.6866` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L6` | `left` | `car_only` | `30000000-0000-4000-8000-000000000006` | `occupied` | `0.9912` | `0.9944` | `0.9514` | `1.0000` | `0.9811` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L7` | `left` | `car_only` | `30000000-0000-4000-8000-000000000007` | `occupied` | `0.9774` | `0.9856` | `0.9203` | `1.0000` | `0.9673` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L8` | `left` | `car_only` | `30000000-0000-4000-8000-000000000008` | `occupied` | `0.9573` | `0.9538` | `0.9129` | `1.0000` | `0.9585` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L9` | `left` | `car_only` | `30000000-0000-4000-8000-000000000009` | `occupied` | `0.9663` | `0.9625` | `0.8904` | `1.0000` | `0.9528` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L10` | `left` | `car_only` | `30000000-0000-4000-8000-000000000010` | `occupied` | `0.9710` | `0.9759` | `0.8096` | `0.9914` | `0.9232` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L11` | `left` | `car_only` | `30000000-0000-4000-8000-000000000011` | `occupied` | `0.9692` | `0.9804` | `0.8676` | `1.0000` | `0.9471` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L12` | `left` | `car_only` | `30000000-0000-4000-8000-000000000012` | `available` | `0.2999` | `0.3200` | `0.0000` | `0.3119` | `0.2017` | `available` | `0` | TBD (B-P...) |
| `B1` | `L13` | `left` | `car_only` | `30000000-0000-4000-8000-000000000013` | `occupied` | `0.9740` | `0.9835` | `0.7915` | `0.9880` | `0.9167` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L14` | `left` | `car_only` | `30000000-0000-4000-8000-000000000014` | `available` | `0.3028` | `0.3200` | `0.0000` | `0.3137` | `0.2029` | `available` | `0` | TBD (B-P...) |
| `B1` | `L15` | `left` | `car_only` | `30000000-0000-4000-8000-000000000015` | `available` | `0.2813` | `0.3051` | `0.0000` | `0.2947` | `0.1906` | `available` | `0` | TBD (B-P...) |
| `B1` | `L16` | `left` | `car_only` | `30000000-0000-4000-8000-000000000016` | `available` | `0.2906` | `0.3063` | `0.0000` | `0.3007` | `0.1945` | `available` | `0` | TBD (B-P...) |
| `B1` | `L17` | `left` | `car_only` | `30000000-0000-4000-8000-000000000017` | `available` | `0.2718` | `0.2771` | `0.0000` | `0.2774` | `0.1794` | `available` | `0` | TBD (B-P...) |
| `B1` | `L18` | `left` | `car_only` | `30000000-0000-4000-8000-000000000018` | `available` | `0.2821` | `0.2923` | `0.0000` | `0.2898` | `0.1875` | `available` | `0` | TBD (B-P...) |
| `B1` | `L19` | `left` | `car_only` | `30000000-0000-4000-8000-000000000019` | `occupied` | `0.8513` | `0.9054` | `0.4514` | `0.6995` | `0.6560` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `L20` | `left` | `car_only` | `30000000-0000-4000-8000-000000000020` | `available` | `0.2903` | `0.3082` | `0.0000` | `0.3013` | `0.1949` | `available` | `0` | TBD (B-P...) |
| `B1` | `L21` | `left` | `car_only` | `30000000-0000-4000-8000-000000000021` | `available` | `0.3156` | `0.3200` | `0.0000` | `0.3213` | `0.5405` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `R1` | `right` | `car_only` | `30000000-0000-4000-8000-000000000022` | `occupied` | `0.9857` | `0.9909` | `0.9285` | `1.0000` | `0.9719` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `R2` | `right` | `car_only` | `30000000-0000-4000-8000-000000000023` | `occupied` | `0.9557` | `0.9518` | `0.8946` | `1.0000` | `0.9516` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `R3` | `right` | `car_only` | `30000000-0000-4000-8000-000000000024` | `occupied` | `0.8745` | `0.9064` | `0.6095` | `0.7951` | `0.7532` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `R4` | `right` | `car_only` | `30000000-0000-4000-8000-000000000025` | `occupied` | `0.9863` | `0.9885` | `0.8676` | `1.0000` | `0.9505` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `R5` | `right` | `car_only` | `30000000-0000-4000-8000-000000000026` | `occupied` | `0.9636` | `0.9562` | `0.5532` | `0.8429` | `0.7709` | `occupied` | `1` | TBD (B-P...) |
| `B1` | `R6` | `right` | `car_only` | `30000000-0000-4000-8000-000000000027` | `available` | `0.2172` | `0.2482` | `0.0000` | `0.2327` | `0.1505` | `available` | `0` | TBD (B-P...) |
| `B1` | `R7` | `right` | `car_only` | `30000000-0000-4000-8000-000000000028` | `available` | `0.0902` | `0.1031` | `0.0000` | `0.0967` | `0.0625` | `available` | `0` | TBD (B-P...) |
| `B1` | `R8` | `right` | `car_only` | `30000000-0000-4000-8000-000000000029` | `available` | `0.2645` | `0.3023` | `0.0000` | `0.2834` | `0.1833` | `available` | `0` | TBD (B-P...) |
| `B1` | `R9` | `right` | `car_only` | `30000000-0000-4000-8000-000000000030` | `available` | `0.2650` | `0.3028` | `0.0000` | `0.2839` | `0.1836` | `available` | `0` | TBD (B-P...) |
| `B1` | `R10` | `right` | `car_only` | `30000000-0000-4000-8000-000000000031` | `available` | `0.2800` | `0.3200` | `0.0000` | `0.3000` | `0.1940` | `available` | `0` | TBD (B-P...) |
| `B1` | `R11` | `right` | `car_only` | `30000000-0000-4000-8000-000000000032` | `available` | `0.2641` | `0.3018` | `0.0000` | `0.2829` | `0.1830` | `available` | `0` | TBD (B-P...) |
| `B1` | `R12` | `right` | `car_only` | `30000000-0000-4000-8000-000000000033` | `available` | `0.2265` | `0.2588` | `0.0000` | `0.2426` | `0.1569` | `available` | `0` | TBD (B-P...) |
| `B1` | `R13` | `right` | `car_only` | `30000000-0000-4000-8000-000000000034` | `available` | `0.0552` | `0.0631` | `0.0000` | `0.0592` | `0.0383` | `available` | `0` | TBD (B-P...) |
| `B1` | `R14` | `right` | `car_only` | `30000000-0000-4000-8000-000000000035` | `available` | `0.0000` | `0.0000` | `0.0000` | `0.0000` | `0.0000` | `available` | `0` | TBD (B-P...) |
| `B1` | `R15` | `right` | `car_only` | `30000000-0000-4000-8000-000000000036` | `available` | `0.0000` | `0.0000` | `0.0000` | `0.0000` | `0.0000` | `available` | `0` | TBD (B-P...) |
| `B1` | `R16` | `right` | `car_only` | `30000000-0000-4000-8000-000000000037` | `available` | `0.0000` | `0.0000` | `0.0000` | `0.0000` | `0.0000` | `available` | `0` | TBD (B-P...) |
| `B1` | `R17` | `right` | `car_only` | `30000000-0000-4000-8000-000000000038` | `available` | `0.2800` | `0.3200` | `0.0000` | `0.3000` | `0.1940` | `available` | `0` | TBD (B-P...) |
| `B1` | `R18` | `right` | `car_only` | `30000000-0000-4000-8000-000000000039` | `available` | `0.2144` | `0.2450` | `0.0000` | `0.2297` | `0.1485` | `available` | `0` | TBD (B-P...) |
| `B1` | `R19` | `right` | `car_only` | `30000000-0000-4000-8000-000000000040` | `available` | `0.1787` | `0.2043` | `0.0000` | `0.1915` | `0.1238` | `available` | `0` | TBD (B-P...) |
| `B1` | `M1` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000041` | `available` | `0.1011` | `0.1155` | `0.0000` | `0.1083` | `0.0700` | `available` | `0` | TBD (B-P...) |
| `B1` | `M2` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000042` | `available` | `0.2751` | `0.1918` | `0.0000` | `0.2442` | `0.1581` | `available` | `0` | TBD (B-P...) |
| `B1` | `M3` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000043` | `available` | `0.3058` | `0.2206` | `0.0000` | `0.2745` | `0.1777` | `available` | `0` | TBD (B-P...) |
| `B1` | `M4` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000044` | `available` | `0.2729` | `0.1760` | `0.0000` | `0.2364` | `0.1531` | `available` | `0` | TBD (B-P...) |
| `B1` | `M5` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000045` | `available` | `0.3644` | `0.2762` | `0.0000` | `0.3326` | `0.2153` | `available` | `0` | TBD (B-P...) |
| `B1` | `M6` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000046` | `available` | `0.3930` | `0.3068` | `0.0000` | `0.3624` | `0.2346` | `available` | `0` | TBD (B-P...) |
| `B1` | `M7` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000047` | `available` | `0.3294` | `0.2707` | `0.0000` | `0.3093` | `0.2002` | `available` | `0` | TBD (B-P...) |
| `B1` | `M8` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000048` | `available` | `0.2337` | `0.2045` | `0.0000` | `0.2246` | `0.1453` | `available` | `0` | TBD (B-P...) |
| `B1` | `M9` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000049` | `available` | `0.2178` | `0.2003` | `0.0000` | `0.2133` | `0.1380` | `available` | `0` | TBD (B-P...) |
| `B1` | `M10` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000050` | `available` | `0.2100` | `0.2000` | `0.0000` | `0.2085` | `0.1349` | `available` | `0` | TBD (B-P...) |

#### Area B2 — STEER Hub (`camera_id: cam-area-b2-01`, `producer_id: occupancy-area-b2-01`, `27` SENTRY bays)

| Area | `slot_id` | Zone | `compatibility` | Provisional `space_id` (`CANDIDATE-2026-10-30.2`) | `initial_state` | `model_1` | `model_2` | `model_3` | `model_4` | `mean` | `final_state` | `final_id` | Backend Display Code |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `B2` | `L1` | `left` | `car_only` | `30000000-0000-4000-8000-000000000101` | `occupied` | `0.9119` | `0.5144` | `0.9466` | `0.8670` | `0.8663` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L2` | `left` | `car_only` | `30000000-0000-4000-8000-000000000102` | `occupied` | `0.8785` | `0.6648` | `0.9269` | `0.8809` | `0.8750` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L3` | `left` | `car_only` | `30000000-0000-4000-8000-000000000103` | `available` | `0.0787` | `0.1186` | `0.0000` | `0.0803` | `0.0558` | `available` | `0` | TBD (B-P...) |
| `B2` | `L4` | `left` | `car_only` | `30000000-0000-4000-8000-000000000104` | `occupied` | `0.8561` | `0.6625` | `0.9270` | `0.8572` | `0.8620` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L5` | `left` | `car_only` | `30000000-0000-4000-8000-000000000105` | `occupied` | `0.8636` | `0.7735` | `0.9327` | `0.8897` | `0.8892` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L6` | `left` | `car_only` | `30000000-0000-4000-8000-000000000106` | `occupied` | `0.8561` | `0.7774` | `0.8374` | `0.8453` | `0.8374` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L7` | `left` | `car_only` | `30000000-0000-4000-8000-000000000107` | `occupied` | `0.8703` | `0.8895` | `0.8305` | `0.8606` | `0.8544` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L8` | `left` | `car_only` | `30000000-0000-4000-8000-000000000108` | `occupied` | `0.8561` | `0.8222` | `0.8470` | `0.8681` | `0.8543` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L9` | `left` | `car_only` | `30000000-0000-4000-8000-000000000109` | `occupied` | `0.8195` | `0.9245` | `0.8998` | `0.8782` | `0.8816` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L10` | `left` | `car_only` | `30000000-0000-4000-8000-000000000110` | `occupied` | `0.9229` | `0.9229` | `0.8442` | `0.8787` | `0.8777` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `L11` | `left` | `car_only` | `30000000-0000-4000-8000-000000000111` | `occupied` | `0.8458` | `0.8711` | `0.8643` | `0.8643` | `0.8622` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `M1` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000123` | `occupied` | `0.7137` | `0.5530` | `0.9395` | `0.8422` | `0.8281` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `M2` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000124` | `occupied` | `0.9247` | `0.6500` | `0.9261` | `0.9105` | `0.8920` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `M3` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000125` | `occupied` | `0.9618` | `0.6033` | `0.9338` | `0.8841` | `0.8851` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `M4` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000126` | `occupied` | `1.0000` | `0.8499` | `0.9147` | `0.9044` | `0.9169` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `M5` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000127` | `occupied` | `0.7374` | `0.6783` | `0.8134` | `0.8106` | `0.7874` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R1` | `right` | `car_only` | `30000000-0000-4000-8000-000000000112` | `occupied` | `0.8289` | `0.4748` | `0.9561` | `0.8510` | `0.8468` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R2` | `right` | `car_only` | `30000000-0000-4000-8000-000000000113` | `occupied` | `0.8395` | `0.5763` | `0.9349` | `0.8951` | `0.8688` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R3` | `right` | `car_only` | `30000000-0000-4000-8000-000000000114` | `occupied` | `0.7200` | `0.6336` | `0.9283` | `0.8574` | `0.8392` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R4` | `right` | `car_only` | `30000000-0000-4000-8000-000000000115` | `occupied` | `0.9734` | `0.7980` | `0.9240` | `0.9227` | `0.9183` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R5` | `right` | `car_only` | `30000000-0000-4000-8000-000000000116` | `occupied` | `0.7542` | `0.5837` | `0.8224` | `0.8026` | `0.7804` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R6` | `right` | `car_only` | `30000000-0000-4000-8000-000000000117` | `occupied` | `0.8445` | `0.7806` | `0.8974` | `0.8762` | `0.8693` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R7` | `right` | `car_only` | `30000000-0000-4000-8000-000000000118` | `available` | `0.9180` | `0.7700` | `0.5800` | `0.8564` | `0.7603` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R8` | `right` | `car_only` | `30000000-0000-4000-8000-000000000119` | `available` | `0.9000` | `0.7700` | `0.5800` | `0.8532` | `0.7563` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R9` | `right` | `car_only` | `30000000-0000-4000-8000-000000000120` | `available` | `0.8990` | `0.7692` | `0.5800` | `0.8525` | `0.7558` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R10` | `right` | `car_only` | `30000000-0000-4000-8000-000000000121` | `available` | `0.8860` | `0.7583` | `0.5800` | `0.8442` | `0.7494` | `occupied` | `1` | TBD (B-P...) |
| `B2` | `R11` | `right` | `car_only` | `30000000-0000-4000-8000-000000000122` | `available` | `0.8270` | `0.7092` | `0.5800` | `0.8074` | `0.7209` | `occupied` | `1` | TBD (B-P...) |

#### Area B3 — Sparta Gym (`camera_id: cam-area-b3-01`, `producer_id: occupancy-area-b3-01`, `23` SENTRY bays, `L10` = PWD)

| Area | `slot_id` | Zone | `compatibility` | Provisional `space_id` (`CANDIDATE-2026-10-30.2`) | `initial_state` | `model_1` | `model_2` | `model_3` | `model_4` | `mean` | `final_state` | `final_id` | Backend Display Code |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `B3` | `L1` | `left` | `car_only` | `30000000-0000-4000-8000-000000000301` | `occupied` | `0.9354` | `0.6985` | `0.8406` | `0.9261` | `0.8748` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L2` | `left` | `car_only` | `30000000-0000-4000-8000-000000000302` | `occupied` | `0.9571` | `0.7162` | `0.7406` | `0.9192` | `0.8421` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L3` | `left` | `car_only` | `30000000-0000-4000-8000-000000000303` | `occupied` | `0.9364` | `0.7793` | `0.7406` | `0.9111` | `0.8420` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L4` | `left` | `car_only` | `30000000-0000-4000-8000-000000000304` | `occupied` | `0.9580` | `0.7393` | `0.8669` | `0.9401` | `0.8971` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L5` | `left` | `car_only` | `30000000-0000-4000-8000-000000000305` | `occupied` | `0.9857` | `0.7670` | `0.8572` | `0.9379` | `0.8997` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L6` | `left` | `car_only` | `30000000-0000-4000-8000-000000000306` | `occupied` | `0.9200` | `0.9620` | `0.2396` | `0.8540` | `0.6597` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L7` | `left` | `car_only` | `30000000-0000-4000-8000-000000000307` | `occupied` | `0.9952` | `0.8552` | `0.9447` | `0.9751` | `0.9555` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L8` | `left` | `car_only` | `30000000-0000-4000-8000-000000000308` | `occupied` | `0.8864` | `0.7660` | `0.9365` | `0.9405` | `0.9135` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L9` | `left` | `car_only` | `30000000-0000-4000-8000-000000000309` | `occupied` | `0.9200` | `0.6698` | `0.9467` | `0.9420` | `0.9131` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `L10` | `left` | `car_only` | `30000000-0000-4000-8000-000000000310` | `available` | `0.1348` | `0.3025` | `0.0000` | `0.1044` | `0.0922` | `available` | `0` | TBD (B-P...) |
| `B3` | `M1` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000311` | `occupied` | `0.9200` | `0.3848` | `0.8928` | `0.3782` | `0.6402` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `M2` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000312` | `occupied` | `0.9153` | `0.3661` | `0.8341` | `0.3379` | `0.6010` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `M3` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000313` | `occupied` | `0.9200` | `0.4000` | `0.9421` | `0.3836` | `0.6612` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `M4` | `middle` | `car_only` | `30000000-0000-4000-8000-000000000314` | `occupied` | `0.8941` | `0.8686` | `0.9328` | `0.9399` | `0.9234` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R1` | `right` | `car_only` | `30000000-0000-4000-8000-000000000315` | `occupied` | `0.9087` | `0.7189` | `0.9111` | `0.9367` | `0.9018` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R2` | `right` | `car_only` | `30000000-0000-4000-8000-000000000316` | `occupied` | `0.9129` | `0.8958` | `0.9104` | `0.9366` | `0.9198` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R3` | `right` | `car_only` | `30000000-0000-4000-8000-000000000317` | `occupied` | `0.9057` | `0.8087` | `0.8890` | `0.9333` | `0.9012` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R4` | `right` | `car_only` | `30000000-0000-4000-8000-000000000318` | `occupied` | `0.8883` | `0.8334` | `0.8973` | `0.9346` | `0.9045` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R5` | `right` | `car_only` | `30000000-0000-4000-8000-000000000319` | `occupied` | `0.9113` | `0.7045` | `0.8176` | `0.9226` | `0.8623` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R6` | `right` | `car_only` | `30000000-0000-4000-8000-000000000320` | `occupied` | `0.9014` | `0.6868` | `0.9115` | `0.9367` | `0.8976` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R7` | `right` | `car_only` | `30000000-0000-4000-8000-000000000321` | `occupied` | `0.9024` | `0.7860` | `0.9469` | `0.9420` | `0.9222` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R8` | `right` | `car_only` | `30000000-0000-4000-8000-000000000322` | `occupied` | `0.8908` | `0.8444` | `0.9402` | `0.9410` | `0.9235` | `occupied` | `1` | TBD (B-P...) |
| `B3` | `R9` | `right` | `car_only` | `30000000-0000-4000-8000-000000000323` | `occupied` | `0.9048` | `0.4547` | `0.9267` | `0.4832` | `0.6988` | `occupied` | `1` | TBD (B-P...) |

#### Area B4 — Albert Einstein Building (`camera_id: cam-area-b4-01`, `producer_id: occupancy-area-b4-01`, `27` SENTRY bays)

| Area | `slot_id` | Zone | `compatibility` | Provisional `space_id` (`CANDIDATE-2026-10-30.2`) | `initial_state` | `model_1` | `model_2` | `model_3` | `model_4` | `mean` | `final_state` | `final_id` | Backend Display Code |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `B4` | `L1` | `left` | `car_only` | `30000000-0000-4000-8000-000000000201` | `occupied` | `0.7757` | `0.5272` | `0.4500` | `0.9024` | `0.6875` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `L2` | `left` | `car_only` | `30000000-0000-4000-8000-000000000202` | `occupied` | `0.6777` | `0.5224` | `0.8400` | `0.9024` | `0.8089` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `L3` | `left` | `car_only` | `30000000-0000-4000-8000-000000000203` | `occupied` | `0.9683` | `0.6053` | `0.9200` | `0.9024` | `0.8887` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `L4` | `left` | `car_only` | `30000000-0000-4000-8000-000000000204` | `occupied` | `0.9712` | `0.5600` | `0.9500` | `0.9028` | `0.8953` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `L5` | `left` | `car_only` | `30000000-0000-4000-8000-000000000205` | `occupied` | `0.9622` | `0.5600` | `0.9500` | `0.9024` | `0.8938` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `L6` | `left` | `car_only` | `30000000-0000-4000-8000-000000000206` | `occupied` | `0.9474` | `0.5600` | `0.7400` | `0.9024` | `0.8181` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `L7` | `left` | `car_only` | `30000000-0000-4000-8000-000000000207` | `occupied` | `0.8003` | `0.4229` | `0.7800` | `0.9024` | `0.7963` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `L8` | `left` | `car_only` | `30000000-0000-4000-8000-000000000208` | `occupied` | `0.9044` | `0.5600` | `0.7900` | `0.9024` | `0.8291` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R1` | `right` | `car_only` | `30000000-0000-4000-8000-000000000209` | `occupied` | `0.9955` | `0.8204` | `0.3900` | `0.9024` | `0.7288` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R2` | `right` | `car_only` | `30000000-0000-4000-8000-000000000210` | `occupied` | `0.8596` | `0.5558` | `0.9200` | `0.9024` | `0.8675` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R3` | `right` | `car_only` | `30000000-0000-4000-8000-000000000211` | `occupied` | `0.9495` | `0.5600` | `0.9200` | `0.9024` | `0.8814` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R4` | `right` | `car_only` | `30000000-0000-4000-8000-000000000212` | `occupied` | `0.9815` | `0.5600` | `0.9300` | `0.9024` | `0.8897` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R5` | `right` | `car_only` | `30000000-0000-4000-8000-000000000213` | `occupied` | `0.9729` | `0.5600` | `0.9400` | `0.9024` | `0.8919` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R6` | `right` | `car_only` | `30000000-0000-4000-8000-000000000214` | `occupied` | `0.9662` | `0.5600` | `0.9500` | `0.9024` | `0.8944` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R7` | `right` | `car_only` | `30000000-0000-4000-8000-000000000215` | `occupied` | `0.9885` | `0.5600` | `0.9300` | `0.9024` | `0.8907` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R8` | `right` | `car_only` | `30000000-0000-4000-8000-000000000216` | `occupied` | `0.9859` | `0.5600` | `0.9400` | `0.9024` | `0.8938` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R9` | `right` | `car_only` | `30000000-0000-4000-8000-000000000217` | `occupied` | `0.9055` | `0.5600` | `0.9100` | `0.9024` | `0.8713` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `R10` | `right` | `car_only` | `30000000-0000-4000-8000-000000000218` | `occupied` | `0.8091` | `0.4988` | `0.7400` | `0.9024` | `0.7912` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M1` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000219` | `occupied` | `0.9479` | `0.7218` | `0.7800` | `0.9024` | `0.8483` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M2` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000220` | `occupied` | `0.8247` | `0.6459` | `0.7800` | `0.8648` | `0.8072` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M3` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000221` | `occupied` | `0.7654` | `0.8553` | `0.7800` | `0.8367` | `0.8080` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M4` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000222` | `occupied` | `0.5916` | `0.5069` | `0.7800` | `0.8648` | `0.7583` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M5` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000223` | `occupied` | `0.8907` | `0.5681` | `0.7800` | `0.9024` | `0.8244` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M6` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000224` | `occupied` | `0.8484` | `0.6042` | `0.7800` | `0.9024` | `0.8216` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M7` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000225` | `occupied` | `0.7031` | `0.5600` | `0.7800` | `0.8648` | `0.7804` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M8` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000226` | `occupied` | `0.8717` | `0.5600` | `0.7800` | `0.9024` | `0.8207` | `occupied` | `1` | TBD (B-P...) |
| `B4` | `M9` | `moto` | `motorcycle_only` | `30000000-0000-4000-8000-000000000227` | `occupied` | `0.7951` | `0.5600` | `0.7800` | `0.9024` | `0.8092` | `occupied` | `1` | TBD (B-P...) |

</details>

---

## 2. Slot Types (`car_only` / `motorcycle_only`) & Admin/Faculty Reservations

- **Strict two-type enum (`car_only | motorcycle_only`):** Every parking space in `src/parking_occupancy/geometry.py` and `configs/polygons/*.json` is explicitly typed as either **`car_only`** or **`motorcycle_only`**. We **do not support `mixed` slots** so stall polygons and capacity rules remain unambiguous:
  - **Area `B2` (22 total):** `22 car_only`, `0 motorcycle_only`, `0 mixed`.
  - **Area `B3` (20 total, provisional):** `20 car_only` (`L1–L9`, `R1–R10`, `C1`; includes accessible PWD bay `R10`), `0 motorcycle_only`, `0 mixed`.
  - **Area `B4` (27 total):** `18 car_only` (`L1–L8`, `R1–R10`), `9 motorcycle_only` (`MB1–MB9`), `0 mixed`.
  - **`B1` / `B5`:** Will follow the same strict `car_only | motorcycle_only` classification upon calibration.
- **Admin / Faculty Reservations (`Lot A` & `B1–B5` policy):**
  - **Lot `A` is outside our `B1–B5` scope.**
  - Within `B1–B5`, the vision service emits **physical occupancy only** (`occupied | available | unknown`) and **never handles driver identities, plates, permits, or role reservations** (`SEC-02`). Any admin/faculty or reserved-bay flags belong strictly in the backend space metadata table and are overlaid on top of physical occupancy in the backend/UI.

---

## 3. Cameras, Slot Coverage, `device_id` Mapping, & Multi-Camera Execution

### One Camera and One `device_id` per Area

Our topology assigns **1 fixed overhead/oblique camera per sub-area** and **1 unique `device_id` (`producer_id`) per camera**, matching the backend requirement of **one API key per device** (`SEC-01`):

| Camera ID | `device_id` (`producer_id`) | Areas & Slots Covered | Auth Key Scope | Status |
|---|---|---|---|---|
| `cam-area-b2-01` | `occupancy-area-b2-01` | All **22** bays in Area `B2` (`...0101`–`...0122`) | 1 API key (`occupancy-area-b2-01`) | Active |
| `cam-area-b4-01` | `occupancy-area-b4-01` | All **27** bays in Area `B4` (`...0201`–`...0227`) | 1 API key (`occupancy-area-b4-01`) | Active |
| `cam-area-b3-01` | `occupancy-area-b3-01` | All **20** bays in Area `B3` (`...0301`–`...0320`) | 1 API key (`occupancy-area-b3-01`) | Active (provisional) |
| `cam-area-b1-01` | `occupancy-area-b1-01` | All Area `B1` bays | 1 API key (`occupancy-area-b1-01`) | Planned |
| `cam-area-b5-01` | `occupancy-area-b5-01` | All Area `B5` bays | 1 API key (`occupancy-area-b5-01`) | Planned |

### Can the System Run Multiple Cameras Simultaneously?

**Yes.** The occupancy stack is designed to run multiple areas (`B2`, `B3`, `B4`, and future `B1`, `B5`) concurrently:

1. **Shared Model Sessions, Isolated Camera State:** In `scripts/lots_b2_b4/fusion_4model.py`, ONNX Runtime sessions (`YOLOX-L` and `MiDaS-small`) are cached once under `_ONNX_CACHE` (guarded by `_CACHE_LOCK`), so multiple camera threads/workers share model weights in memory instead of reloading models per lot. Meanwhile, each camera maintains its own homography, `PolygonMap`, `boot_id`, `FreshnessTracker`, `StateSmoother`, and monotonic `sequence_number`.
2. **Per-Device Independent Streams:** In deployment (`python -m parking_occupancy --config configs/cameras/area_b<n>.yaml`), each camera authenticates independently with its own `producer_id` and per-device API key so a stall or offline event on one camera never blocks or corrupts telemetry from other areas.
3. **Combined Local Throughput:** Running [`scripts/run_lots_b2_b4_local.py`](../scripts/run_lots_b2_b4_local.py) already executes full 4-model inference across all 3 active areas (`B2` + `B3` + `B4`, **69 slots**), while [`scripts/lot_b3/change_monitor.py`](../scripts/lot_b3/change_monitor.py) handles shadow-robust (`change_threshold: 0.35`, `persist_frames: 3`) quiet suppression + `20s` active bursts (`<= 30s`, i.e. `>= 2` full updates/min).

---

## 4. Reading Format (CSV-Driven HTTP `POST` Contract & Fields)

### CSV Output -> HTTP `POST` Mapping

Our 4-model pipeline (`scripts/lots_b2_b4/fusion_4model.py`) produces the authoritative per-slot CSV row schema:

```csv
area,slot_id,zone,compatibility,space_id,initial_state,model_1,model_2,model_3,model_4,mean,final_state,final_id,backend_display_code
B2,L1,left,car_only,30000000-0000-4000-8000-000000000101,occupied,0.9119,0.5144,0.9466,0.8457,0.8261,occupied,1,TBD (B-P...)
B2,L3,left,car_only,30000000-0000-4000-8000-000000000103,available,0.0787,0.1186,0.0000,0.1052,0.0822,available,0,TBD (B-P...)
B2,R7,right,car_only,30000000-0000-4000-8000-000000000118,available,0.9180,0.7700,0.5360,0.8618,0.7913,occupied,1,TBD (B-P...)
B4,L1,left,car_only,30000000-0000-4000-8000-000000000201,occupied,0.9044,0.5600,0.7900,0.8930,0.8242,occupied,1,TBD (B-P...)
B4,MB1,moto,motorcycle_only,30000000-0000-4000-8000-000000000219,occupied,0.7951,0.5600,0.7500,0.8930,0.7998,occupied,1,TBD (B-P...)
```

- **Weighted Fusion Formula:** `mean = 0.15 * model_1 (Geometry) + 0.10 * model_2 (Contextual) + 0.35 * model_3 (YOLOX-L Vehicle Priority) + 0.40 * model_4 (Top-Down SENTRY Slot + YOLO Re-Analysis) + Truth-Check Bias (reconciled against YOLO vehicle count)`
- **Final Classification:** `final_state = "occupied"` (`final_id = 1`) when `mean >= 0.50`; `final_state = "available"` (`final_id = 0`) when `mean < 0.50`.

### HTTP Transport & Envelope (`CANDIDATE-2026-10-30.2`, `schema_version: "1.0.0"`)

We **accept your proposed HTTP `POST` JSON contract** (`202 Accepted` Receipt):
- **`POST /api/v1/observations/occupancy`** — slot observations driven by the finalized CSV rows (or stale `unknown` updates)
- **`POST /api/v1/devices/heartbeats`** — periodic device liveness pings

Implemented in `src/parking_occupancy/events.py` (`build_occupancy_event` & `build_heartbeat_event`):

| Backend Question | Wire JSON Field | Type / Rule | Source / Semantics |
|---|---|---|---|
| Unique event ID per reading? | `event_id` | UUIDv4 string | **Yes.** Unique per emitted reading; **preserved identically on retries** (bounded retry queue `maxlen=100`, `2.0s–60.0s` backoff) for backend deduplication / idempotency. |
| Schema & event discriminator | `schema_version`, `event_type` | `"1.0.0"`, `"occupancy_observation"` \| `"device_heartbeat"` | Constant schema version and typed event names. |
| Timestamp | `occurred_at` | RFC 3339 UTC string (`...Z`) | UTC emission timestamp (`YYYY-MM-DDTHH:MM:SSZ`), preserved across retries. |
| Producer / key identity | `producer_id` | String | Camera `device_id` (e.g. `occupancy-area-b2-01`). |
| Correlation ID | `correlation_id` | `null` | **Always `null`** per decoupling rules (never coupled to gate/access attempts). |
| Lot & slot identity | `data.lot_code`, `data.space_id` | `"B"`, UUID string | Mapped from `(area, slot_id)` in `configs/polygons/area_b*.json`. |
| Status | `data.physical_status` | `"occupied"` \| `"available"` \| `"unknown"` | From CSV `final_state` (`final_id` `1 -> occupied`, `0 -> available`), or `unknown` on stale frame (`> 30.0s`). |
| Confidence | `data.confidence` | Float `[0.0, 1.0]` or `null` | Numeric score when `occupied`/`available`; **strictly `null`** when `unknown`. *(See calibration note below.)* |
| Process restart detection | `data.boot_id` | UUIDv4 string | Generated once per service process startup. |
| Sequence number | `data.sequence_number` | Monotonic integer (`>= 1`) | Incremented strictly per emitted observation within a `boot_id`. |
| Calibration & model metadata | `data.calibration_version`, `data.model_version` | Strings | e.g. `area-b2-4model-v1` and `sentry-4model-b2-b4-v1`. |

> **Important Clarifying Question for Backend on `confidence` when `physical_status == "available"`:**
> In the CSV, `mean` is the fused **occupancy probability** $P(\text{occupied}) \in [0, 1]$, so an empty slot like `B2 L3` has CSV `mean = 0.0822`. On the wire (`CANDIDATE-2026-10-30.2` / `06_SMOOTHING_FRESHNESS_AND_EVENTS.md`), `data.confidence` represents confidence *in the reported `physical_status`* (`1 - 0.0822 = 0.9178` certainty that `L3` is `"available"`). Please confirm that you expect status certainty (`0.9178` for `available`) rather than raw `P(occupied)` (`0.0822`). Both are reflected in [`sample_b2_b4_messages.json`](sample_b2_b4_messages.json).
>
> *Optional batch note:* For the high-change full final-state updates (`>= 2` full refreshes/minute across active lots), we can either stream the 22–27 slot `occupancy_observation` events per area to `POST /api/v1/observations/occupancy` or wrap them into a single JSON array if you expose a `/batch` endpoint.

---

## 5. Reporting Frequency, Lightweight Change-Monitor Script, & Freshness / Silent-Camera Rules

### Two-Tier Change-Monitor Cadence

To avoid flooding the backend (or wasting GPU/CPU cycles) on stationary overnight or static lots while ensuring rapid updates during busy arrival/departure windows, reporting uses a **two-tier monitor architecture**:

1. **Quiet / No-Significant-Change State (`occupancy` `POST`s suppressed):**
   - A **small, lightweight monitor script** watches incoming camera frames / bay ROIs continuously for visual change.
   - **When there is no significant change in vehicles**, no heavy 4-model CSV regeneration or occupancy `POST` spam is sent to the backend.
   - Only `device_heartbeat` events continue every **`60s`** per camera so the backend knows the camera is healthy. *(Note: in quiet periods, the baseline `EventEmitter` can optionally send an anti-entropy refresh every `refresh_interval_s = 300.0s` if desired, or keep occupancy traffic strictly change-driven.)*
2. **Active / High-Change State (`>= 2` full final-state updates per minute):**
   - When the monitor script detects significant vehicle changes across bays (entries, exits, or multi-slot visual deltas), it invokes full 4-model fusion (`M1–M4`), updates the authoritative CSV, and ships **updated full final-state data to the backend at least 2 times every 1 minute (`<= 30s` cadence)** for each active monitored camera (`B2`, `B4`, and `B3` when onboarded).
   - Once traffic settles and the CSV state stabilizes, the pipeline returns cleanly to quiet monitoring (`60s` heartbeats only).

### Silent-Camera Timeout -> `unknown` (Critical Heartbeat vs. Occupancy Rule)

| Layer | Threshold | Trigger Condition | Effect |
|---|---|---|---|
| **Camera-side (`FreshnessTracker`)** | **`30.0 seconds`** (`freshness_threshold_s: 30.0`) | No freshly processed video frame from camera source for `> 30.0s` | Transitions every space on that camera to `physical_status: "unknown"`, `confidence: null`, and emits observations. Heartbeats never reset frame freshness. |
| **Backend-side (Recommended)** | **`120–180 seconds`** (`2–3` missed `60s` heartbeats) | No **`device_heartbeat`** *and* no `occupancy_observation` received for `120–180s` | Marks all spaces under that camera's `producer_id` as `unknown` (`stale`) on the dashboard/API. |

> **Critical Backend Design Rule:** Because occupancy `POST`s are **intentionally suppressed when parked cars are stationary**, the backend **MUST use `device_heartbeat` (`60s` interval) — never occupancy message silence alone —** to determine whether a camera has gone offline. If a backend timeout waits only for `occupancy_observation` messages, a quiet lot with zero car movement would falsely flip to `unknown`.

---

## 6. Reported States

The service emits strictly **3 states** (`PhysicalStatus` in [`src/parking_occupancy/geometry.py`](../src/parking_occupancy/geometry.py)):

| `physical_status` | CSV `final_id` | `confidence` Rule | When Emitted |
|---|---|---|---|
| `"occupied"` | `1` | Float in `[0.50, 1.00]` | Vehicle confirmed inside stall polygon (`mean >= 0.50` and temporally smoothed). |
| `"available"` | `0` | Float in `[0.00, 1.00]` | Stall clear (`mean < 0.50` and temporally smoothed). |
| `"unknown"` | *(freshness override)* | **`null` (mandatory)** | Camera feed silent/stale `> 30.0s`, disconnected, occluded, or awaiting startup calibration. |

- **No `"uncertain"` enum state:** We never emit an `"uncertain"` string status; ambiguity is represented strictly by lowering the numeric `confidence` score (and borderline frame jitter is filtered by temporal hysteresis smoothing before emission).

---

## 7. Test Data, CSV Snapshots, & Local Simulator Commands

### 1. Sample Message File (`CANDIDATE-2026-10-30.2`)

Use **[`docs/sample_b2_b4_messages.json`](sample_b2_b4_messages.json)** as your JSON integration fixture. It is built directly from real 4-model audit results and includes:
- Verbatim excerpt of `outputs/lots_b2_b4/lot_b2_b4_occupancy.csv` rows
- Valid `occupancy_observation` payloads for:
  - `B2 L1` (`car_only`, `occupied`, CSV `mean = 0.8261`)
  - `B2 L3` (`car_only`, `available`, CSV `mean = 0.0822` -> wire `confidence = 0.9178`)
  - `B2 R7` (`car_only`, far-end stacked slot recovered from `initial_state=available` to `occupied`, CSV `mean = 0.7913`)
  - `B4 L1` (`car_only`, `occupied`, CSV `mean = 0.8242`)
  - `B4 MB1` (`motorcycle_only`, `occupied`, CSV `mean = 0.7998`)
  - `B2 L1` stale transition (`physical_status = "unknown"`, `confidence = null`)
- Valid `device_heartbeat` payloads for `occupancy-area-b2-01` and `occupancy-area-b4-01`

### 2. Local CSV & 4-Model Pipeline Runner (Produces 69-Bay CSV + Mock SENTRY Events)

From `ai_services/parking_occupancy/`:

```bash
python scripts/run_lots_b2_b4_local.py
python scripts/lot_b3/change_monitor.py --selftest
```

Outputs `outputs/lots_b2_b4/lot_b2_b3_b4_occupancy.csv` (**69 rows** across `B2`, `B3` & `B4`: `67/69` occupied, `B2 = 21/22`, `B3 = 19/20`, `B4 = 27/27`), per-lot CSVs, per-lot and combined 2D slot maps (`lot_b2_2d_map.png`, `lot_b3_2d_map.png`, `lot_b4_2d_map.png`, `lot_b2_b3_b4_combined_2d_map.png`), and validates 69 mock SENTRY events (`correlation_id: null`). *(Note: `outputs/` is gitignored locally; run the command above to generate the full 69-row CSV.)*

### 3. Single-Camera CLI Simulator (`SyntheticDetector` Mock Mode)

Run without external YOLO downloads or a live backend server (with `PYTHONPATH=src`, or after `pip install -e .`):

```bash
PYTHONPATH=src python -m parking_occupancy \
  --config configs/cameras/area_b2.yaml \
  --still ui/samples/area_b2_raw.jpg \
  --synthetic-detector \
  --backend-mode mock
```

Swap `--config configs/cameras/area_b4.yaml` (with a B4 image) to simulate Area `B4`. Switching to `--backend-mode real` only requires your staging ingest URL and per-device API keys (`SEC-01`).

### 4. Wire Contract & Idempotency Tests

```bash
PYTHONPATH=src python -m pytest tests/contract/test_events.py -q
```

---

## Backend Team Action Items to Unblock Integration

1. **Canonical Slot Mapping Seed:** Provide your `(area, slot_id) -> (B-P... display code, database UUID)` table for `B2` (22 bays), `B3` (20 bays), and `B4` (27 bays).
2. **Per-Device Credentials (`SEC-01`):** Issue one API key per `device_id`: `occupancy-area-b2-01`, `occupancy-area-b4-01`, and `occupancy-area-b3-01` (with `b1-01` / `b5-01` reserved for expansion).
3. **`confidence` Convention for `available` Slots:** Confirm whether you expect certainty in `physical_status` (`1 - P(occupied) = 0.9178` for `B2 L3`) or raw `P(occupied)` (`0.0822`).
4. **Silent-Camera Timeout Confirmation:** Confirm `120–180s` timeout driven by **`device_heartbeat`** (`60s` interval) rather than `occupancy_observation` silence so quiet unchanged lots do not false-stale.
5. **High-Change Refresh Ingestion & Staging URL:** Confirm whether `<= 30s` full final-state updates (`>= 2` refreshes/min during active changes) should hit single-event `POST /api/v1/observations/occupancy` or an optional batch endpoint, and share the staging ingest base URL.
