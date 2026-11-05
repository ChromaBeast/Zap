# Production operations checklist

Status of items that live outside the Dart code. "Verified" means seen in this
repo; "Console" means it must be checked in Firebase/Google Cloud/Coturn.

| Item | Status |
|---|---|
| Ephemeral TURN credentials (`GetTurnCredentials`, see `turn_hardening.md`) | Verified in repo |
| Static TURN `user=` entry removed from Coturn after rollout | Console/server: confirm |
| TURN bandwidth/usage alerting on the Coturn host | Console/server: not found, add |
| Minimum-version force update (Android, iOS via Remote Config) | Verified; no Windows key, Windows uses its own updater |
| Per-route kill switch: Remote Config `disabled_transfer_routes` | Added; fails open |
| Firebase budget alerts (Cloud Billing) and RTDB/Functions usage alerts | Console: add |
| Per-user quotas on callables | Exists for people lookup and transfer requests; extend for new callables |
| App Check | Client shipped; see `app_check_rollout.md` |
| Rules tests in CI | `npm run test:rules` (needs JDK 21 on the runner) |
| Per-route transfer failure telemetry | Open: only WebRTC phase timings are reported today |
| Android device-matrix transfer tests | Open: needs physical/Firebase Test Lab devices |

## Kill switch usage
In Remote Config set `disabled_transfer_routes` to e.g. `nearby_native` and
publish. Clients pick it up on their next Remote Config fetch (app-update
check). Valid ids: `lan_socket`, `nearby_native`, `nearby_compat`,
`webrtc_direct`. If every candidate route is disabled the app ignores the
list so sending is never blocked entirely.
