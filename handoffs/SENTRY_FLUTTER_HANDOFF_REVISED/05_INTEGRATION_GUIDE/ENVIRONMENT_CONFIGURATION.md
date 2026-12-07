# Environment Configuration

> **DRAFT — PREPARATION ONLY · NOT FROZEN · NOT AUTHORIZED FOR DISTRIBUTION · SOURCE/MOCK ONLY.**
> Flutter consumer sign-offs: PENDING · WP2-EX-01: PROPOSED — NOT ADOPTED · Git: DEFERRED · No native PostgreSQL or deployment authorization.

## 1. Public configuration keys (from the repository scaffold)

| Key | Meaning | Local example | Demo placeholder |
|---|---|---|---|
| `API_BASE_URL` | Backend origin (protocol + host + port), **without** route paths | `http://127.0.0.1:8000` | `https://backend.example.invalid` |
| `WS_BASE_URL` | Reserved for realtime updates — **no WebSocket contract exists; do not connect** | `ws://127.0.0.1:8000` | `wss://backend.example.invalid` |
| `DATA_SOURCE` | `mock` or `api` | `mock` | `api` |

These are public, non-secret values. Pass them with `--dart-define-from-file=config/local.json` (copy from `config/local.example.json`; keep your real `local.json` out of submissions if it contains a LAN address). Tokens are runtime values in secure storage and are **never** configuration.

## 2. Addressing by platform (local backend mode, when authorized)

| Client | Use | Why |
|---|---|---|
| Windows desktop on the same PC as the backend | `http://127.0.0.1:<port>` | Loopback works for local desktop apps |
| Android **emulator** (standard AVD) | `http://10.0.2.2:<port>` | `10.0.2.2` is the emulator's alias for the host machine's loopback |
| Physical Android phone | `http://<server LAN IP or DNS>:<port>` | The phone's own `localhost` is the phone; use the server's address on the same network |

Never commit or submit a developer's personal LAN address in shared documentation; keep it in an untracked local config file.

## 3. Network and firewall considerations

- The backend must listen on the interface the device can reach (loopback for same-PC; a LAN interface only when a physical device needs it).
- The host firewall must allow the backend port only on the test network.
- Campus/guest Wi-Fi may use client isolation or captive portals that block device-to-PC traffic; verify reachability on the actual network.
- PostgreSQL must never be exposed to devices.

## 4. Development-only HTTP limitations

- Plain `http://` is acceptable only for loopback/LAN development.
- Android blocks cleartext HTTP by default for modern target SDKs; a debug-only network security configuration scoped to the development host is needed for local testing, and must not be present in release builds.
- Never send real credentials over plain HTTP.

## 5. Future TLS requirements (deployment, not authorized)

HTTPS (and WSS if a realtime contract is ever approved) with a trusted certificate; no certificate-validation bypasses; no hard-coded certificates or keys in the app; restricted CORS on the server side.

## 6. Timeouts and retries (client design guidance, not contract)

- Pick connect/receive timeouts per call; for password reset keep receive timeouts above the server padding (≥3 s request, ≥1 s verify).
- Read-only calls (`getOwnProfile`): bounded retry with backoff (for example at most 2 retries).
- State-changing calls: **no automatic retry**; follow the per-operation `503` rules in [ERROR_HANDLING.md](../01_SHARED_API_CONTRACT/ERROR_HANDLING.md).
- `429`: wait at least `Retry-After` seconds.
