# Audit 2027 — Current State & Handoff

Source: full audit run 2026-12-12 (app, website, backend, platforms). This file is
the single source of truth for handoff: current state, one list of open items, and
a dated log. Only the coordinator edits it; worker agents return a report.

## Summary

- **Released 1.0.91+102 on 2026-12-12** (PR #131 merged to `main`, tag `v1.0.91`).
- **Backend** (`zap-by-sheersh`): Firestore indexes (`blockedUsers.blockedUid`), RTDB and
  Firestore rules, all 22 `social_nudge` functions plus the scheduled
  `SweepExpiredTransferData`, `APP_CHECK_MODE=monitor`, `maxInstances` 50.
- **Android:** Play internal track, promoted to closed testing (alpha). No production track.
- **Desktop:** GitHub release v1.0.91 with a Windows installer (unsigned) and a macOS DMG
  (ad-hoc signed), each with a signed update feed for 1.0.91+102.
- **Website:** production serves the new security headers, `llms.txt`, `security.txt`, 404.
- **Checks at release:** `flutter analyze lib`, code-size and ratchet scripts, 1576 tests,
  coverage 70%, dev APK, web build, functions tests (166) and rules tests (63), website build.
- **Not verified:** the leaked GCP key is not confirmed revoked (see Open items, O1).

## Rules for any agent continuing this work
- Read `AGENTS.md` first. Never hand-edit generated Dart. Never commit secrets.
- Functions/methods <= 80 lines, files <= 600 lines (`dart run scripts/check_dart_code_size.dart`).
- Checks: `flutter analyze lib`, the narrowest relevant `flutter test <file>`, and
  `npm test` in `functions/social_nudge` for backend work.
- Do not commit unless the user asks. Stay inside your work package's file scope.
- Update the status table, Open items and the log when you finish.

## Work package status

Legend: `DONE` (code changed, checks run) · `PARTIAL` (remaining work is in Open items).

| ID | Package | Status | Delivered |
|----|---------|--------|-----------|
| W0-1 | Restore `pubspec.yaml` header | DONE | `name:` / `description:` lines restored |
| WP-A | Telemetry opt-in | DONE | `TelemetryConsent` (default off) for Analytics, Crashlytics, Performance; one-time consent card for existing users |
| WP-B | Safe receive defaults | DONE | `quickAccept` default off; per-friend trust no longer flips the global flag; `AutoAcceptGuard` (risky extensions, >1 GiB, >50 files); sanitized sender labels |
| WP-C | QR / profile / onboarding / history | DONE | `ScanCodeGate`, person-QR to add-friend (never auto-send), OS share sheet for QR link, real @handle, logout states, history bulk-delete summary |
| WP-D | Accessibility & tokens | PARTIAL | `AppTokens.progressFor` contrast, nav/toast/strip semantics, focus ring, reduced motion, predictive back for push routes. Device verification open (O9) |
| WP-E | Backend hardening | DONE | Per-uid rate limits (friend request 10/min, 50/day, 100 pending; accept/remove/block 30/min; claim handle 5/min, 20/day), fuller account deletion, `maxInstances` 50, RTDB size caps, Firestore schemas and index |
| WP-F | Platform config | DONE | Android `ACCESS_LOCAL_NETWORK` added, `SCHEDULE_EXACT_ALARM` removed; iOS `PrivacyInfo.xcprivacy` and Info.plist cleanup; web manifest/meta; Windows installer firewall rule |
| WP-G | Website | DONE | Contrast, skip link, mobile nav, hardened `/api/alpha-signup`, security headers + report-only CSP, `security.txt`, `llms.txt`, JSON-LD, `DESIGN.md` rewritten |
| WP-H | Translations | DONE | 57 keys x 13 locales; runtime transfer status strings, 'Nearby device' fallbacks and nearby_permissions strings remain English (O7) |
| WP-I | Nearby/local receive hardening | PARTIAL | Guard + sanitized labels on local/nearby receive; remote dismiss no longer rejects; presence caps; `/nearby/request` limits (3 pending, 10/min/IP, 30/min global); `/nearby/cancel` not an oracle. Needs 2-device test (O10) |
| WP-J | Recovery / ETA / errors | PARTIAL | "Ask {name} to send it again" + "Copy resend request"; `ErrorFeedbackMapper`; ETA smoothing; >2 GiB banner. Low-storage destination highlight open (O8) |
| WP-K | App follow-ups | DONE | QR scanner fixes, person-QR to add-friend, `HistoryService.getEntry`, predictive back, telemetry consent card |
| WP-M | Build + tester prep | DONE | Version 1.0.91+102, `docs/TESTER_GUIDE.md`, Android 12L+ `CHANGE_WIFI_STATE` fix (error 8033), 46 dependency upgrades, 6 stale docs removed |

Repo hygiene (2026-12-12): extra worktrees removed; old branches backed up to
`~/zap-archive/zap-old-branches-2026-12-12.bundle` then deleted. Nothing unique was lost.

## Open items

### Owner-only (cannot be done by agents)
All owner actions (O1 leaked GCP key revocation, O2 Apple, O3 Play Console,
O4 legal/website, O5 Windows signing, O6 Windows firewall rule, alerts, Vercel
secret) are tracked once, with status, in the owner checklist of
[`release_and_ops.md`](release_and_ops.md#owner-checklist-each-item-once). The
leaked key (O1) is the blocker for wider testing.

### Engineering follow-ups
- **O7 Translations:** localize remaining English-only strings (runtime transfer status
  labels such as `transferRuntimeStatusLabel` and 'Connecting…', 'Nearby device' fallbacks,
  nearby_permissions strings); re-check that the WP-B/C/D strings added before WP-H are all
  in the ARBs (`dart run scripts/generate_app_copy.dart`, `flutter gen-l10n`).
- **O8** Highlight the destination row in the accept dialog on low storage.
- **O9** TalkBack/VoiceOver device verification of the new semantics; predictive back for
  go_router `CustomTransitionPage`s.
- **O10** Two-device test of nearby/local receive hardening and the presence/request limits.
  Local-share dismiss still rejects the request (remote and friend share keep it pending):
  decide and align.
- **O11** RTDB: lock `users/$uid/friends` after adding a callable-maintained mirror; stop the
  recipient from rewriting `files/fileCount/totalSize` on accept (move accept into a callable).
- **O12** `collectionGroup('public')` email lookup in
  `lib/features/transfers/shared/services/transfer/requests/transfer_request_service_utils.dart`
  is denied by rules: confirm it is dead code and remove it (still present in code).
- **O13** Tests still missing: friend_share prompt branches (dismiss, decline failure, guard
  routing), scan screen, profile handle/logout, new a11y semantics, local_share (only
  accept-policy covered), onboarding, QR.
- **O14** Legacy UX findings never rechecked since 2026-08: Radar and Global Search screens undocumented/reachable (C8), notification settings sheet reachable in the UI (C7), and the remaining items of the old static UX audit. Verify in the app; the old file is gone (git history).

### Backlog (not scheduled)
- **B1** Passkeys / Google / Apple sign-in, biometric unlock.
- **B2** Direct Share shortcuts, iOS share extension, Live Activities.
- **B3** Ephemeral X25519 + rotating presence IDs for nearby transfers; bind the nearby
  server to the Wi-Fi interface (it still binds any IPv4 for hotspot safety).
- **B4** Receiver-side retry for failed transfers (needs a protocol change); lift the 2 GiB
  internet cap.
- **B5** Shorebird in the Android CI release; bump `android_minimum_version`.
- **B6** Windows crash reporting, analytics funnel events, backend alerts.

Total: owner items in `release_and_ops.md`, 8 engineering, 6 backlog. Removed as done: deploy order and
`blockedUid` backfill (0 docs), telemetry prompt for existing users, scanned-person-QR in
add-friend, `HistoryService.getEntry`, `Zap://` case check in `qr_scanner_manager.dart`
(no case-sensitive scheme check remains), `dart format` diff review.

## Log
- 2026-12-12: Progress file created; W0-1 done; wave 1 dispatched.
- 2026-12-12: Wave 1 finished (WP-A..G). Repo-wide analyze, size check, full test bundle, functions tests and website build pass.
- 2026-12-12: Wave 2 finished and merged (PR #131, v1.0.91+102). Worktrees cleaned, deps upgraded, emulator smoke test on Android API 34 passed (found/fixed Nearby 8033).
- 2026-12-12: Pushed to main. CI on the PR #131 merge commit failed on two timing-flaky tests (`connection_timing_reporter_test`, `remote_share_accept_test_cases` "asks again when the chosen folder is also full"); both passed locally 12/12. Fixed by waiting for async work instead of zero-length delays (commits 518a1781, 924d4a4f). "Analyze, Test, and Guardrails" green on 924d4a4f; other jobs green on 2248d584.
- 2026-12-12: Release pipeline checked: tag `v*` triggers `deploy_android.yml` (internal track) and `deploy_windows.yml`. All Android secrets exist. `WINDOWS_PFX_*` not set, so the Windows installer ships unsigned. Production release gated on the owner checklist in `docs/release_and_ops.md`.
- 2026-12-12: RELEASED 1.0.91+102.
  - Backend deployed to `zap-by-sheersh`: indexes (`blockedUsers.blockedUid` READY), RTDB + Firestore rules, all 22 `social_nudge` functions (+ scheduled `SweepExpiredTransferData`). `APP_CHECK_MODE=monitor` via `functions/social_nudge/.env`; maxScale 50 verified on Cloud Run. Pre-deploy data check: 10 profiles, all `visibility` values valid; 0 `blockedUsers` docs, no backfill needed. Post-deploy: unauthenticated callables rejected, alphaSignup 400 on bad input, no ERROR logs.
  - Android: `v1.0.91` tag -> Play internal track, promoted to closed testing (alpha); Dart symbols uploaded to Crashlytics.
  - Desktop: tag run failed (windows-latest image lost `unzip`, flutter-action exit 127). Fixed in `deploy_windows.yml` (commit afe900fd), re-dispatched with publish=true: GitHub release v1.0.91 published (Windows installer unsigned, macOS DMG ad-hoc signed) with signed update feeds for 1.0.91+102.
  - Website: production serves the new security headers, llms.txt, security.txt, 404.
  - Leaked GCP key: could NOT be checked. Project `unishare-sheersh` is not accessible to sheershjaiswal@gmail.com (deleted or other account). Owner must confirm it is revoked.
- 2026-12-12: Docs pass: consolidated open items, verified a sample of "done" claims in code.
