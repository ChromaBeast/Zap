# Audit 2027 — Fix Progress & Handoff

Source: full audit run 2026-12-12 (app, website, backend, platforms). Scores in the
"Before" column come from that audit. This file is the single source of truth for
handoff. Only the coordinator (main session) edits it; worker agents return a
report and the coordinator records it here.

Status legend: `TODO` · `IN PROGRESS` · `DONE` (code changed + checks run) ·
`PARTIAL` · `BLOCKED` · `VERIFY` (needs device/runtime check)

## Rules for any agent continuing this work
- Read `AGENTS.md` first. Never hand-edit generated Dart. Never commit secrets.
- Functions/methods <= 80 lines, files <= 600 lines (`dart run scripts/check_dart_code_size.dart`).
- Checks: `flutter analyze lib`, the narrowest relevant `flutter test <file>`, and
  `npm test` in `functions/social_nudge` for backend work.
- Do not commit unless the user asks. Stay inside your work package's file scope.
- Update this file's status table and the log at the bottom when you finish.

## Wave 0 — Coordinator
| ID | Task | Status | Notes |
|----|------|--------|-------|
| W0-1 | Restore corrupted `pubspec.yaml` line 1-2 | DONE | Split `name:` and `description:` back onto separate lines |

## Wave 1 — Work packages (parallel, disjoint file scopes)
Verification after all packages (2026-12-12): `flutter analyze lib` clean (2 pre-existing infos in
`app_markdown_parser.dart`, `transfer_notification_stage.dart`), `check_dart_code_size` OK,
full bundled test suite passes, `functions/social_nudge` `npm test` 166 pass + `npm run test:rules` 63 pass,
website `tsc` + `npm run build` pass. Nothing committed.

| ID | Package | Status | Result / notes |
|----|---------|--------|----------------|
| WP-A | Telemetry opt-in | DONE | New `TelemetryConsent` (default OFF) applied to Analytics + Crashlytics + Performance at bootstrap, on toggle and after sign-out erase. Existing users who never touched the toggle become "off" (no re-prompt yet). |
| WP-B | Safe receive defaults | PARTIAL | `quickAccept` default false; per-friend trust no longer flips global flag (one-time migration `receive.perFriendTrust.v1`); `AutoAcceptGuard` (risky ext, >1 GiB, >50 files) on friend + remote auto-accept; sender label sanitized + `(#id)`; MB formatter fixed; dismiss keeps request pending + decline-failure toast (friend_share only). Not done: guard for local_share/nearby quick-accept; dismiss-vs-decline for remote_share; 6 new strings English-only in non-en ARBs. |
| WP-C | QR/profile/onboarding/history | DONE | `ScanCodeGate` stops toast loop; person-QR message; OS share sheet for QR link; torch tooltip; real @handle on profile; logout timeout/busy/error; onboarding checklist hidden when signed out + animation loop scoped + reduced-motion; history bulk delete = one summary toast + skipped counts + "Select" menu item; setup checklist try/finally + resume refresh. New strings use `AppCopy.translate` (English-only until ARB). |
| WP-D | Accessibility & tokens | PARTIAL | `AppTokens.progressFor` (>=3:1) used for strip/nav tints; strip + toast + nav semantics/live regions; nav bar focusable InkWell w/ focus ring; rail tooltips + badge count; friend tile merged semantics; header badge count; tooltips; PredictiveBack/Cupertino theme transitions; reduced-motion in router; friends "No matches". Not done: other `signalBlue` uses (file glyph, friend tile, markdown, onboarding, scan frame, toast loading icon); predictive back for go_router `CustomTransitionPage`s; no TalkBack/device verification. |
| WP-E | Backend hardening | DONE | New per-uid rate limits (send request 10/min,50/day,100 pending; accept/remove/block 30/min; claim handle 5/min,20/day); account delete now removes RTDB friend mirrors, recipient-side transfers, others' block records, rate nodes, alpha_testers; alphaSignup App Check monitor log; `maxInstances` 50; RTDB `transfer_requests` size caps; Firestore `visibility` enum + `blockedUsers`/`inviteRecords` schemas; collection-group index for `blockedUsers.blockedUid`. RTDB `users/$uid/friends` left client-writable on purpose (client writes the mirror). |
| WP-F | Platform config | DONE | Android: `ACCESS_LOCAL_NETWORK` added, `SCHEDULE_EXACT_ALARM` removed. iOS: `PrivacyInfo.xcprivacy` created + hand-registered in pbxproj, Info.plist cleanup (bg modes removed, local-network copy, photo-add string, export-compliance key). Web: manifest id/scope/shortcuts/orientation any, viewport+OG meta, SW no payload logging. Windows installer: firewall rule (needs elevation). |
| WP-G | Website | DONE | Contrast fixed, skip link, mobile nav, real comparison table, keyboard gallery, form a11y + consent note, relay-accurate copy, delete-account fixes, hardened `/api/alpha-signup` (origin, content-type, validation, timeout, generic errors), security headers + report-only CSP, hero LCP animation fixed, not-found, security.txt, llms.txt, AI crawler robots, JSON-LD offers/author/publisher, DESIGN.md rewritten. Video captions skipped (audio not reviewable). |

## Wave 2 — Follow-ups + tester readiness (done, merged to main via PR #131, v1.0.91+102)
| ID | Package | Status | Result / notes |
|----|---------|--------|----------------|
| WP-I | Nearby/local receive hardening | DONE | AutoAcceptGuard + sanitized sender labels on local/nearby receive; remote dismiss no longer rejects (Review/Decline card); presence caps (expiresAt<=now+2min, 64 peers, field limits); `/nearby/request` limits (3 pending, 10/min/IP, 30/min global -> 429); verification dialog waits up to 4s for open dialog; `/nearby/cancel` no longer an oracle. Server still binds anyIPv4 (hotspot safety). Local-share dismiss still rejects. Needs 2-device test. |
| WP-J | Recovery / ETA / errors | PARTIAL | No safe protocol for receiver-side retry: failed receive now says "Ask {name} to send it again" with "Copy resend request". Raw exceptions replaced by ErrorFeedbackMapper; ETA smoothing + "Calculating…"/"Stalled"; progress semantics; >2 GiB banner in file selection. Not done: highlight destination row in accept dialog on low storage. |
| WP-K | App follow-ups | DONE | QR scanner case fix + single error message; person-QR -> add-friend (search by handle/email, confirm "Add {name}?", never auto-send; uid-only codes ask for @handle); `HistoryService.getEntry`; remaining signalBlue uses fixed; predictive back for go_router push routes (Android); one-time telemetry consent card for existing users. |
| WP-H | Translations | DONE | 57 new keys x 13 locales with real translations; ~45 call sites keyed; leftover hardcoded strings fixed (About version, 'DELETE' phrase localized, etc.). Left English: runtime transfer status strings (`transferRuntimeStatusLabel`, 'Connecting…'), 'Nearby device' fallbacks, nearby_permissions strings. |
| WP-M | Build + tester prep | DONE | All checks green (analyze, size, locator/empty-catch ratchets, 1576 tests, coverage 70%, dev APK, web, functions 166 tests, website build). Version 1.0.91+102 + changelog 102. Docs: `docs/TESTER_GUIDE.md`, `docs/tester_release_preflight.md`. Fixed: Android `CHANGE_WIFI_STATE` maxSdk cap broke Nearby on Android 12L+ (error 8033). 46 dependencies upgraded within constraints. 6 stale docs removed (docs/ 37 -> 31 files). |

Repo hygiene (2026-12-12): all extra worktrees removed; old branches backed up to `~/zap-archive/zap-old-branches-2026-12-12.bundle` (+ uncommitted patches, design_review html) then deleted; merged branches deleted. Nothing unique was lost: the permission-denied fix, TransferOutcome history work and checksum progress already exist in main.

## BLOCKER before sending to testers (owner only)
Revoke the leaked GCP service-account key (private_key_id starts `74713cca999d`, `github-actio…@unishare-she…`). It is in commits `9d05e6aa`/`d0e3a8ba`, reachable from local branches `OSS`, `claude/mac-data-channel-closed-3e108b`, `claude/release-1.0.84`, `fix/transfer-reliability-ui-cleanup`, `wip/snapshot-all` (not in main). Then follow `docs/tester_release_preflight.md`.

## Owner actions required (cannot be done by agents)
1. **Deploy order (backend):** `firebase deploy --only firestore:indexes` -> wait for `blockedUsers.blockedUid` index -> scan `users/*` for `visibility` values outside {discoverable_by_exact_email, hidden, friends_only} and migrate -> `firebase deploy --only database,firestore:rules,functions` -> set `APP_CHECK_MODE=monitor`.
2. Backfill `blockedUid` on existing `blockedUsers` docs (one-off script).
3. **Apple:** open Xcode once to confirm `PrivacyInfo.xcprivacy` is under Runner (hand-edited pbxproj, IDs `A1B2C3D4E5F60718293A4B5C/5D`); enable Push, add `remote-notification` mode, upload APNs key, request multicast entitlement, confirm encryption-exempt answer, align App Store privacy answers.
4. **Play Console:** Data safety form, dataSync foreground-service declaration, `ACCESS_LOCAL_NETWORK` review, web account-deletion URL (`/delete-account`).
5. **Legal/website:** supply controller name/address, retention periods, legal bases, rights contact; confirm JSON-LD author name; set `ALPHA_SIGNUP_PROXY_SECRET` on Vercel; review CSP report-only output then enforce; decide caption/transcript for demo video.
6. Windows installer uses `PrivilegesRequired=lowest`: firewall rule only applies if setup runs elevated — decide on `PrivilegesRequiredOverridesAllowed=dialog`.
7. Decide on a one-time telemetry consent prompt for existing users.

## Known follow-ups from wave 1
- Move new English-only strings (WP-B 6 strings, WP-C ~12 strings, WP-D) into the ARBs and translate (`dart run scripts/generate_app_copy.dart`, `flutter gen-l10n`).
- `qr_scanner_manager.dart` (~44) has the same case-sensitive `Zap://` check as the fixed scan screen.
- Add-friend screen does not consume a scanned `zap://person` code (toast only opens Find people).
- Bulk-remove for history ids outside the loaded window needs get-by-id in `HistoryService`.
- RTDB: lock `users/$uid/friends` after adding a callable-maintained mirror; recipient can rewrite `files/fileCount/totalSize` on accept (move accept into callable).
- Dart `collectionGroup('public')` email lookup in `transfer_request_service_utils.dart` is denied by rules — confirm dead code.
- Add tests: friend_share prompt branches (dismiss, decline failure, guard routing), scan screen, profile handle/logout, new a11y semantics.
- `dart format` by agents may have reformatted other files — review `git diff` before committing.

## Backlog (not in wave 1)
- Passkeys / Google / Apple sign-in, biometric unlock
- Direct Share shortcuts, iOS share extension, Live Activities
- Ephemeral X25519 + rotating presence IDs for nearby transfers; bind server to Wi-Fi interface
- Receiver-side Retry for failed transfers; lift 2 GiB internet cap
- Age gate; privacy-policy rewrite (legal text needs owner/legal sign-off)
- Shorebird in Android CI release; bump `android_minimum_version`
- Windows crash reporting; analytics funnel events; backend alerts
- Tests for `local_share`, onboarding, QR

## Log
- 2026-12-12: Progress file created; W0-1 done; wave 1 dispatched.
- 2026-12-12: Wave 1 finished (WP-A..G). Repo-wide analyze, size check, full test bundle, functions tests and website build all pass. Uncommitted (~220 files changed).
- 2026-12-12: Wave 2 finished and merged (PR #131, v1.0.91+102). Worktrees cleaned, deps upgraded, emulator smoke test on Android API 34 passed (found/fixed Nearby 8033). Remaining: owner steps in docs/tester_release_preflight.md.
- 2026-12-12: Pushed to main. CI on the PR #131 merge commit failed on two timing-flaky tests (`connection_timing_reporter_test`, `remote_share_accept_test_cases` "asks again when the chosen folder is also full"); both pass locally 12/12. Fixed by waiting for the async work instead of fixed zero-length delays (commits 518a1781, 924d4a4f). CI "Analyze, Test, and Guardrails" green on 924d4a4f; other jobs were green on 2248d584.
- 2026-12-12: Release pipeline checked: tag `v*` triggers `deploy_android.yml` (internal track) and `deploy_windows.yml`. All Android secrets exist. `WINDOWS_PFX_BASE64`/`WINDOWS_PFX_PASSWORD` are NOT set, so the Windows installer ships unsigned (SmartScreen "unknown publisher" warning). No release tag was created: production release is gated on the owner steps in `docs/tester_release_preflight.md`.
- 2026-12-12: RELEASED 1.0.91+102.
  - Backend deployed to `zap-by-sheersh`: Firestore indexes (`blockedUsers.blockedUid` READY), RTDB + Firestore rules, all 22 `social_nudge` functions (+ new scheduled `SweepExpiredTransferData`). `APP_CHECK_MODE=monitor` via `functions/social_nudge/.env`; maxScale 50 verified on Cloud Run. Pre-deploy data check: 10 profiles, all `visibility` values valid; 0 `blockedUsers` docs, so no backfill needed. Post-deploy: unauthenticated callables rejected, alphaSignup 400 on bad input, no ERROR logs.
  - Android: `v1.0.91` tag -> Play internal track, promoted to closed testing (alpha); Dart symbols uploaded to Crashlytics. No production track yet (promote manually in Play Console when ready).
  - Desktop: tag run failed (windows-latest image lost `unzip`, flutter-action exit 127). Fixed in `deploy_windows.yml` (commit afe900fd), re-dispatched with publish=true: GitHub release v1.0.91 published (Windows installer unsigned, macOS DMG ad-hoc signed) with signed update feeds for 1.0.91+102.
  - Website: production serves the new security headers, llms.txt, security.txt, 404.
  - Leaked GCP key: could NOT be checked. Project `unishare-sheersh` is not accessible to sheershjaiswal@gmail.com (deleted or other account). Owner must confirm it is revoked.

