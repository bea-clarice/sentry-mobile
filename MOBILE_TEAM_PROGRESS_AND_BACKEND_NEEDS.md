# SENTRY Mobile App — Progress Update & What We Need to Connect

**Project:** SENTRY (Smart Campus Parking & Gate Access — BatStateU TNEU Alangilan)  
**Platform:** Android (Flutter)  
**API Contract Aligned To:** OpenAPI Contract `v1.1.0` (36 Mobile Routes)  
**Status:** Mobile app is built, tested, running on a physical Android phone, and ready to connect to the live backend.

---

## 1. What We Have Finished (Mobile Team Progress)

### Ready for Live Backend & Database
- **All 36 Mobile API Routes Connected:** Sign-in, token refresh, logout, first-time password setup, password change, member profile, face status, vehicles & RFID, parking availability, live bay maps, active parking assignment, gate access history, guest sign-up, guest visits, and visitor QR passes (`BSUAL-XXXX`).
- **Live Real-Time Updates:** Built-in WebSocket connection (`/api/v1/me/live-ticket` → `/api/v1/ws/updates`) to refresh screens automatically when parking availability, bay assignments, or visit approvals change.
- **Built-in Server Switcher & Connection Tester:** The app defaults to Live API mode (`http://127.0.0.1:8765`) and includes a **SENTRY API Server** popup (accessible on the Sign-In screen and in Profile) so we can enter any server URL or IP and immediately test if the backend is reachable.
- **Persistent Sign-In:** Once a user signs in, they stay logged in even after closing and reopening the app — until they explicitly tap **Log Out** (or change their password / their refresh token expires).

### Aligned with Database & AI Parking Rules
- **Exact 127-Slot Campus Map (`MAP-01` / `LAYOUT-01`):** Lots **B1 (50 slots)**, **B2 (27 slots)**, **B3 (23 slots, including PWD bay `L10`)**, and **B4 (27 slots)** render dynamically from backend slot coordinates, plus **Lot B5** as unslotted overflow standby.
- **Vehicle & RFID Rules (`RULES-01`):** Member cars require a plate number; member motorcycles strictly omit plates and use UHF RFID tags (with masked UID display, link request, and lost/damaged reporting). Guest vehicles keep plate numbers.
- **Guest Access Rules (`GUEST-02`):** Guests can self-register, submit/edit/cancel visit requests, view their `BSUAL-XXXX` QR pass once approved, and unlock parking availability on days with an approved visit.
- **Account & Security Rules (`ROUTES-01`):** Two-step first-login setup with 12+ character password policy, admin-only password resets (no self-service reset), and automatic sign-out + warning if a Guard or Administrator tries to log in on mobile (desktop-only roles).

### UI Polish & Device Verification
- Simplified navigation: removed the unnecessary side drawer and turn-by-turn campus route screen, and updated the bottom bar to a clean icon-only layout.
- Dual-mode support: works in **Live API** mode (default) and **Offline Mock** mode (for UI demos without a database).
- Verified checks on `apps/mobile/flutter_project`:
  - `dart analyze`: **0 issues**
  - `flutter test`: **12 / 12 passed**
  - `flutter build apk --debug`: **Built cleanly** and verified on a physical Samsung Android device.

---

## 2. What We Need from the Database / Backend Team

To test everything live from the phone, please provide:

1. **Where the Server Is Running**
   - Either a **live URL / tunnel link** (e.g., ngrok, Cloudflare Tunnel, or hosted server) or a **shared Wi-Fi LAN IP** (e.g., `http://192.168.x.x:8765` with the server bound to `0.0.0.0:8765`), **or** access to your `backend/` folder so we can run `start_dev_server.ps1` locally over USB.

2. **Test Login Accounts in `sentry_dev`**
   - **1 Member account** (Student, Faculty, or Staff): ID + password
   - **1 First-Time Login account**: University ID + temporary general password (so we can test setting a new 12-character password)
   - **1 Guest account**: email + password (ideally with **one approved visit for today** so we can see the `BSUAL-XXXX` pass and unlocked parking availability)
   - *(Optional)* **1 Guard or Admin account**: so we can verify the mobile app blocks desktop-only accounts as required

3. **Sample Data Already in the Database**
   - Lots **B1–B5** populated (127 slots in B1–B4 + B5 overflow)
   - At least 1 car and 1 motorcycle (with RFID) on the test student account
   - 1 active parking assignment/hold and a few sample gate entry/exit logs so those screens can be verified with real data

4. **Backend Version Confirmation**
   - Confirm the running test server matches **Contract `v1.1.0`** and has `/api/v1/me/live-ticket` + WebSocket `/api/v1/ws/updates` turned on.

---

## 3. Coordination with Other Teams (Next End-to-End Checks)

- **AI Parking Team:** Once live slot occupancy updates flow into the DB for Lots B1–B4, we can verify the slot colors (`available`, `occupied`, `held`, `mine`, `unknown`) update live on the phone.
- **Desktop Admin & Guard Team:** We can test approving a guest visit, approving a member vehicle, issuing an admin password reset, and seeing those changes reflect immediately on mobile.

---

## 4. How We Will Test Once Connected

1. Open the SENTRY app on Android (Live API mode).
2. Tap the **server icon** on the Sign-In screen, paste your URL, and tap **Test Connection** (verifies HTTP status, latency, and `Contract v1.1.0`) → **Save URL**.
3. Sign in with each test account and walk through all tabs. If any request fails, the app displays the exact server error and `request_id` so we can send it straight to you for debugging.
