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
| Per-user quotas on callables | Verified: people lookup 30/min, transfer requests 3/min, handle availability 60/min, friend requests 10/min + 50/day + 100 pending, handle claim 5/min + 20/day, accept/remove/block 30/min each. Counters live in RTDB `callable_rate/{uid}/...` |
| Function instance cap | `maxInstances: 50` default via `global_options.ts`; `alphaSignup` keeps 5 |
| Account deletion completeness | Verified in repo: also clears RTDB friend mirrors, friends' transfer records to the user, block records others hold (via `blockedUid`), rate counters and the `alpha_testers` entry. Gaps: see "Account deletion gaps" |
| `alpha_testers` retention | TODO (not built): no TTL. Add a Firestore TTL policy on an `expireAt` field, or a scheduled function that deletes entries with `status != pending` after export plus 90 days. Until then entries live until the owner deletes the account or removes them by hand |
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

## Account deletion gaps
- Block records written before `blockedUid` was added are not found by the
  collection-group cleanup. Backfill once with an admin script that sets
  `blockedUid` to the doc id on every `users/*/blockedUsers/*` doc.
- Transfer records are searched only under the deleted user's friends. Records
  from non-friend senders, `transfer_sessions` and requests the user sent into
  other inboxes (`users/{other}/transfer_requests`) expire through the sweeper.
- `nearby_rate/{kind}/{uid}/...` is not keyed by uid first, so it is left to
  age out.

## Deploy order for the hardening change
1. `firebase deploy --only firestore:indexes` and wait until the
   `blockedUsers.blockedUid` collection-group index is ready.
2. Before `firestore:rules`, check that no `users/*` or `users/*/public/profile`
   doc holds a `visibility` outside `discoverable_by_exact_email`, `hidden`,
   `friends_only`; the rule rejects writes carrying other values.
3. `firebase deploy --only database,firestore:rules,functions`.
