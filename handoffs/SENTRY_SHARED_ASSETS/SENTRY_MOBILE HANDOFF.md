# SENTRY Mobile App (`v1.0.0`) — Team Handoff & Shared Assets Guide

**Last Updated:** December 2, 2026  
**Who this is for:** Flutter Windows (Admin & Guard Desktop App), Backend API, AI Vision (Cameras / Plate / Face), and Hardware (RFID & Gate) teams  
**Mobile GitHub Repo:** https://github.com/Jemst0/sentry-app (`main` branch)  
**Latest App Release (`v1.0.0`):** https://github.com/Jemst0/sentry-app/releases/tag/v1.0.0

---

## 1. Where to Download Everything (Google Drive Links)

All installers, logos, icons, and vehicle graphics are already uploaded to one shared Google Drive folder so you don't have to hunt for files:

| What you need | Link |
|---|---|
| **Main Folder (`SENTRY Mobile v1.0.0`)** | https://drive.google.com/drive/folders/1Q79Br369wfRgLb4DI1ckul4nxv9a7u3s |
| **Shared Assets Kit (`Shared Assets/`)** — grab logos, icons & car images here | https://drive.google.com/drive/folders/1PDMZIfjjfuTHRpDwiMHKivLV-mGFYYeZ |
| **Logos Folder (`Logos/`)** — SVG logos, 1024px PNGs, Windows `.ico`, animated Flutter widget | https://drive.google.com/drive/folders/1jUQ5XGMIsB54-YnT6F7o0jH5pvJXyyRx |
| **Vehicles Folder (`Vehicles/`)** — 7 top-down vehicle images + Flutter color widget | https://drive.google.com/drive/folders/14odRepRV610i6f5gC0RCDTc8igkPbp7s |
| **Campus & UI Folder (`Campus & UI/`)** — campus art, fingerprint art & theme colors | https://drive.google.com/drive/folders/1bvnm_TUO5men3S4EQ6RKG6vXzbhHsR0s |
| **Mock APK (`20.92 MB`)** — works offline with sample data (for demos/testing without a server) | https://drive.google.com/file/d/1jqV2ZCaWmVwQ0rFl3200dbK8vLZ0ljoC/view?usp=drivesdk |
| **Live API APK (`20.92 MB`)** — connects to the real backend server | https://drive.google.com/file/d/1ky5ZSJyTdhxmwr_ZR8Rq0LNn1dbyUPZW/view?usp=drivesdk |

### APK Verification Checksums (`arm64-v8a` Android phones)
- **`sentry-v1.0.0-mock.apk`**: `21,933,493` bytes (`20.92 MB`) — SHA-256: `4DC41BC4A697778243C13C3A00C07D9ADF9B0129F04742B721FB3EC2AC0BC0ED`
- **`sentry-v1.0.0-live-api.apk`**: `21,933,493` bytes (`20.92 MB`) — SHA-256: `78FA7DEF6A9427243498E7D71EA656C7A0628AE02D8E580E25CEBC0D`

---

## 2. What We Already Updated in the Mobile App

Here is a quick summary of the latest mobile app updates so everyone knows what the app already looks and behaves like:

1. **Official SENTRY App Icon & Branding**
   - Added the official BatStateU crimson SENTRY shield logo (`#C8102E`), Android home screen icon, splash screen animation, and updated the app name to **SENTRY**.
2. **Driver-Friendly Dashboard (Easier to Read While Driving)**
   - **Shorter slot names:** Turned long codes like `B-P3-R2` into simple, readable codes like **`B3-R2`**.
   - **No more duplicate info:** Removed the repeated vehicle name on the dashboard card so the screen looks cleaner.
   - **Bigger text & buttons:** Increased text sizes on the dashboard so drivers can glance at their slot easily.
   - **No fake navigation button:** Changed `"Get directions"` to **`"See parking lot"`** — tapping it takes you straight to your assigned lot on the live map.
   - **Accurate gate checkmarks:** The 3 verification checks (Plate/Vehicle, Face, RFID) now follow real backend data. If a vehicle has no RFID tag linked, the 3rd step stays unchecked (`"No RFID tag"`) instead of showing a fake green check.
3. **Official Campus Lots (`B1–B5`) & Clean Lot Maps (`127` Total Slots)**
   - Updated every lot to match the real campus names and slot counts:
     - **Lot B1 · College of Engineering Technology** (`50` slots: `L1–L21` cars, `R1–R19` cars, `M1–M10` motorcycles in the upper-right area)
     - **Lot B2 · STEER Hub** (`27` slots: `L1–L11` cars, `M1–M5` center cars, `R1–R11` cars)
     - **Lot B3 · Sparta Gym** (`23` slots: `L1–L10` cars where `L10` is PWD, `M1–M4` center cars, `R1–R9` cars)
     - **Lot B4 · Albert Einstein Building** (`27` slots: `M1–M9` motorcycles on the left, `L1–L8` cars, `R1–R10` cars)
     - **Lot B5 · Overflow Parking** (extra open-area parking when B1–B4 are full)
   - Fixed the **B1 map spacing** so small slots (`M1–M10` and `R7–R12`) never overlap each other or cover up the text.
4. **Cleaner Map Slots & Navigation Bar**
   - **No messy text in empty slots:** Removed words like `"AVAILABLE"`, `"OPEN"`, `"HELD"`, `"MAINT"`, and `"OFFLINE"` from inside the map boxes. Each box simply shows its slot number (`L3`, `R12`, etc.) using the same colors as the legend.
   - **Easy-to-spot icons:** Maintenance bays show a **wrench icon** and PWD bays show a **wheelchair icon**, with both icons explained in the legend at the top.
   - **Clearer labels & even button sizes:** Renamed confusing labels like `"Blueprint"` to **`"Lot Map"`** / **`"All Lots"`**, made filter pills the same clean height (`42px`), and fixed the broken **Vehicles** icon in the bottom navigation bar.
5. **Real Top-Down Vehicle Graphics & Ghost-Vehicle Bug Fix**
   - Added **7 clean, transparent top-down vehicle images**: **Sedan**, **Supercar (Ferrari-style)**, **SUV**, **Hatchback**, **Pickup**, **Van/MPV**, and **Motorcycle**.
   - The app automatically picks the right shape and paint color based on the user's registered car (so if someone drives a red Ferrari, a red sports car appears on their slot for everyone to see).
   - **Fixed the "ghost vehicle" bug:** Clicking an available, held, or maintenance slot used to falsely show a parked car inside the popup. Empty slots now never store or display a parked vehicle.
6. **Cleaner Flat Buttons & Smaller Download Size (`518 MB → 20.9 MB`)**
   - Removed the heavy red glow shadow under buttons across the app for a cleaner, modern look.
   - Compressed oversized old images, deleted unused files, removed unnecessary debug symbols using Android NDK (`llvm-strip`), and built targeted `arm64-v8a` APKs — shrinking the app size by **~96%** (from `518.3 MB` down to **`20.92 MB`**).

---

## 3. Shared Assets Kit — How to Add These to Flutter Windows (or Web)

All shared files are in **`Shared Assets/`** on Google Drive (and in `handoffs/SENTRY_SHARED_ASSETS/` locally).

### What's Inside Each Folder

- **`Logos/`**
  - `sentry_logo_shield.svg` — Full-color SENTRY shield vector logo (best for headers, docs, and login pages).
  - `sentry_logo_monochrome.svg` — All-white shield logo (best for dark backgrounds or crimson banners).
  - `sentry_logo_1024.png` — High-res transparent PNG version of the shield logo.
  - `sentry_app_icon_1024.png` — High-res app icon (crimson rounded square + white shield).
  - `sentry_app_icon.ico` — Ready-to-use **Windows `.ico` file** (has 16px up to 256px sizes built in).
  - `sentry_shield_logo.dart` — Drop-in Flutter widget that draws the blinking SENTRY logo with zero image files needed.
- **`Vehicles/`**
  - 7 top-down transparent PNG images: `car_sedan.png`, `car_supercar.png`, `car_suv.png`, `car_hatchback.png`, `car_pickup.png`, `car_van.png`, `motorcycle.png`.
  - `bay_vehicle_graphic.dart` — Drop-in Flutter widget that automatically picks the right image from a car's make/model (`Toyota Vios`, `Ferrari 488`, `Fortuner`, `Ranger`, etc.) and tints it to the vehicle's color.
- **`Campus & UI/`**
  - `ceafa_building.png`, `fingerprint.png`, `sentry_car.png`, `sentry_motor.png`
  - `sentry_tokens.dart` — Full Light & Dark mode color palette for Flutter.

### Official SENTRY Colors (Copy-Paste Reference)

| Purpose | Light Mode | Dark Mode | Where it's used |
|---|---|---|---|
| **SENTRY Red (Primary)** | `#C8102E` | `#C8102E` | Main buttons, active tabs, assigned bay (`Mine`) |
| **Deep Maroon** | `#991B1B` | `#991B1B` | Gradient end in header banners |
| **Page Background** | `#F8FAFC` | `#000000` | Main screen background |
| **Card Background** | `#FFFFFF` | `#121215` | Cards, dialogs, bottom sheets |
| **Border / Divider** | `#E2E8F0` | `#24242A` | Card outlines and divider lines |
| **Main Text** | `#0F172A` | `#FFFFFF` | Titles and main labels |
| **Muted Text** | `#64748B` | `#94A3B8` | Subtitles and helper notes |
| **Available / Success** | `#059669` | `#10B981` | Open bays & passed checks |
| **Held / Warning** | `#D97706` | `#F59E0B` | Reserved/held bays & warnings |
| **PWD Blue** | `#0284C7` | `#38BDF8` | Wheelchair accessible (`PWD`) icon & badge |

### 3-Step Setup for the Flutter Windows Team
1. **Update the Windows `.exe` Icon:** Copy `Logos/sentry_app_icon.ico` into your project at `windows/runner/resources/app_icon.ico` and rebuild.
2. **Add the Vehicle Images:** Copy all 7 PNGs from `Vehicles/` into your `assets/vehicles/` folder, and add `- assets/vehicles/` under `flutter: assets:` in `pubspec.yaml`.
3. **Reuse the Flutter Widgets & Colors:** Drop `sentry_shield_logo.dart`, `bay_vehicle_graphic.dart`, and `sentry_tokens.dart` into your `lib/core/` folder so desktop and mobile look like one unified app. *(Tip: keep buttons flat without colored glow shadows so both apps match cleanly.)*

---

## 4. What We Need From Each Team Next

### A. For the Flutter Windows Team (Desktop Admin & Guard App)
1. **Match the Design & Icons:** Use the new `.ico` app icon, `SentryShieldLogo`, `SentryTokens` colors, and flat buttons (no red glow under buttons).
2. **Match the Parking Maps:**
   - Use the same 5 official lot names (`Lot B1 · College of Engineering Technology` to `Lot B5 · Overflow Parking`) and 127 slot IDs.
   - Use the shared `BayVehicleGraphic` sprites on the Guard Monitor map so desktop guards and mobile drivers see the same cars in the same bays.
   - Show short bay codes like `B3-R2`, use the **wrench** and **wheelchair** icons for Maintenance and PWD, and **do not show a parked vehicle** in your popup if a bay is empty/available.
3. **Keep Vehicle Info Clean on Admin Actions:** When an Admin approves or edits a user's vehicle, make sure `make`, `model`, and `color` (and `body_type` if chosen) are saved cleanly — that's what powers the synced vehicle icons for everyone.
4. **Send Live Updates on Guard Actions:** Make sure reassigning a slot, releasing a bay, or toggling a bay's Maintenance switch sends a live WebSocket refresh (`lot_availability` / `assignment`) so drivers see the change right away.

### B. For the Backend API Team
1. **Only Send Vehicle Details When a Bay is Occupied (`GET /api/v1/parking/maps/{lot_code}`):**
   - When a slot is `occupied` (or actively assigned to someone), include:
     ```json
     "vehicle": {
       "make": "Ferrari",
       "model": "488 GTB",
       "color": "red",
       "body_type": "supercar"
     }
     ```
     *(For privacy, please do **not** send plate numbers, student IDs, or owner names in the public lot map.)*
   - When a slot is `available`, `held`, `maintenance`, or `unknown`, **set `"vehicle": null` or leave it out** so empty slots never display a ghost vehicle.
2. **Lock in the Official `B1–B5` Layout & Names:** Make sure `/api/v1/parking/maps/{lot_code}` and `/api/v1/admin/parking/slot-table` use the official names (`Lot B1 · College of Engineering Technology` ... `Lot B5 · Overflow Parking`) and non-overlapping coordinates (`B1` canvas `586×436`).
3. **Send Real Gate Check Flags (`GET /api/v1/me/history` & `assignment` WebSocket):** Please include simple true/false flags like `plate_matched`, `face_matched`, `rfid_matched`, and `rfid_linked` on entry attempts so the dashboard flip-card checkmarks always match reality.
4. **Share a Live Test Server + Test Logins:** Once staging or campus LAN hosting is up, share the base URL (`http://<ip>:8765` or HTTPS) and sample test accounts (`student`, `faculty`, `staff`, `guest`, `admin`, `guard`) so we can test `sentry-v1.0.0-live-api.apk` end to end.

### C. For the AI Vision & Hardware Teams
1. **Confirm Final Slot Numbers with Backend:** Older AI docs listed `B2` with `22` bays (vs `27`), `B3` with `20` bays and `R10` PWD (vs `23` bays and `L10` PWD), and `B4` motorcycles as `MB1–MB9` (vs `M1–M9`). Please double-check the exact final slot list with the Backend team so every camera polygon matches the app map.
2. **Keep Reporting Camera Drops as `unknown`:** If a camera disconnects or goes blurry, keep sending `camera_offline: true` / `status: "unknown"` instead of leaving old `occupied` data stuck on the map.
3. **Push Gate Reads Immediately:** Keep sending LPR (plate + vehicle make/color if detected), ArcFace, and UHF RFID scans to the Backend right away so the driver's app updates live at the gate.
