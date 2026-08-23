# UX & Cross-Platform Findings

Date: 2026-08-23 · Scope: full-app UX audit + Windows/Web platform readiness.
Method: static analysis of live journeys, dependency surface, and compile
portability. Every claim carries a `file:line` anchor. Companion context:
`docs/feature_compatibility_matrix.md`, `docs/security_audit_nearby_transport.md`,
`docs/transfer_architecture_analysis.md`.

---

## Part 1 — UX improvement plan

### 1.1 Critical friction (blocks or confuses a core task)

| # | Finding | Location | Fix |
|---|---------|----------|-----|
| C1 | **"Delete file and history" runs immediately with no confirmation** — permanent local-file deletion from an overflow-menu tap | `history_item_widget.dart:129-133`, `history_feature_state.dart:166-187` | Wrap `removeEntry(deleteFile: true)` in `AppConfirmDialog` naming the file |
| C2 | **Android can't change default save location**; "Change" silently disabled, no explanation | `transfers_settings_card.dart:35-36,72-74` | Hide row on Android + subtitle "Saved to Downloads/Zap (system-managed)", or adopt SAF persistable URI |
| C3 | **`/person` invite link auto-fires a friend request** on open — no "who are you adding?" step; bad params fail silently to Home; error leaks `e.toString()` | `app_router.dart:170-191` | Confirm screen ("Add {name}?") before `sendFriendRequestToIdentity`; land on Requests tab |
| C4 | Home target list titled **"Nearby Devices" but lists cloud devices/friends with fabricated signal bars** (hardcoded 0.9/0.85/0.75) | `device_picker_section.dart:88-118,144,173` | Retitle "Send To"; drop fake RSSI or derive real values for true nearby peers only |
| C5 | **Receiver-side failures offer no Retry** — recovery maps timeouts to "Setup Checklist", checksums to "View Receipt"; resume-from-byte already exists on sender paths | `transfer_progress_item_recovery.dart:25-58`; cf. `remote_share_recovery_mixin.dart:138`, resume support `remote_share_webrtc_mixin.dart:157-174` | Make Retry the primary receiver recovery action |
| C6 | "Share Link" only copies to clipboard; payload is a bare `zap://person?uid=…` custom scheme that dies outside installed apps | `add_friend_screen.dart:196,224-232` | Use OS share sheet (`share_plus`); move to https app-links that redirect into the app |
| C7 | Notification settings sheet **unreachable**: Profile ▸ Notifications routes to generic Settings; `NotificationSettingsSheet.show` has zero call sites despite quiet-hours/per-friend/per-device overrides being fully built | `profile_screen.dart:133-137`; `notification_settings_sheet.dart:23` | Wire the tile to the sheet (also revives the finished `notification_prefs_upsert_v1` callable pipeline) |
| C8 | Radar & Global Search screens advertised in docs exist as files but are unrouted/unimported | `docs/SCREENS.md:54-66` vs `app_router.dart` | Delete screens or mark "planned" in docs |

### 1.2 High-value improvements

| # | Finding | Location | Fix |
|---|---------|----------|-----|
| H1 | Accept-dialog size always `"%.2f MB"` → a 3 GB file reads "3072.00 MB" (both receivers) | `remote_share_webrtc_accept.dart:90`, `local_share_receiver_mixin.dart:103-108` | Reuse `shared/utils/transfer_string_utils.dart` humanizer |
| H2 | Sender shown as raw UID when name lookup fails ("Device: $senderId") | `remote_share_webrtc_accept.dart:57,88` | Fallback "Android • a1b2…" short-hash label |
| H3 | Discovery toggle doesn't say that "Nearby" makes you discoverable to strangers on LAN; enabling is silent | `discovery_mode_selector.dart:35-53` | One-line status caption under selector ("Visible to nearby devices") |
| H4 | Trusted-friend auto-accept fully silent except transient toast — users miss that files were accepted | `remote_share_webrtc_accept.dart:27-76` | Persistent "Auto-accepted from {friend} — Undo" chip until transfer starts |
| H5 | Clipboard scanned on every resume, no opt-out; Android 12+ shows paste nags; dismissal not persisted | `home_screen.dart:68-88` | Gate behind setting; persist dismissal for session |
| H6 | Presence grey dot conflates "offline" and "chose to hide" | `friend_list_tile.dart:123`; semantics `home_header_visibility.dart:12-16` | Subtitle "Offline or hidden"; green strictly = shareOnlineStatus true |
| H7 | History mutates controller state during build (`searchQuery.value = …`) — jank/rebuild-loop risk | `history_screen.dart:24-29` | Consume route args in initState |
| H8 | QR screen error copy is crypto jargon ("Sign in to build your broadcast credentials.") and its Retry is a no-op setState while unauthenticated | `show_qr_screen.dart:146-159` | Plain copy; re-run real init; disable Retry until authed |

### 1.3 Polish

- Banner close button: no tooltip, deprecated `splashRadius` — `promoted_notifications_banner.dart:90-96`
- Send-screen QR icon-only button unlabeled — `transfer_action_buttons.dart:74-86`
- History overflow menu trigger unlabeled — `history_item_widget.dart:93-94`
- Bare spinner dialogs during friend lookup/send — `remote_share_friend_send_lookup_mixin.dart:10`, `remote_share_friend_send_mixin.dart:103`
- Friends tab uses full-screen indeterminate spinner vs Home's skeleton warmup — `friends_tab.dart:26-28`
- One primary button morphs across three jobs ("Add Files"/"Remove Invalid Files"/"Choose Target") — `transfer_action_buttons.dart:34-38`; prefer stable "Continue" + separate invalid count
- "Add Friend" disabled state says only "Pending" (already-friend vs awaiting-response indistinguishable) — `add_friend_screen.dart:154-159`
- Empty target picker section vanishes entirely instead of showing a "Connect a device or add a friend" CTA — `device_picker_section.dart:48-56,159-161`

### 1.4 Accessibility

- Only 9 `Semantics(` uses across all features; transfer progress/accept dialogs announce nothing structured → add phase+percent labels and terminal-state live regions (`transfer_progress_item_content*.dart`)
- Icon-only buttons mostly unlabeled: ~12 tooltips repo-wide; missing on banner X, send-QR icon, history menu, device-card menus
- Reduced motion honored in only 5 files (onboarding ×2, checklist, auth wordmark); route transitions and entrance staggers ignore `AppMotion.isReduced` (`app_motion.dart:61-82` helpers exist unused) — e.g. `action_buttons_section.dart:102-105`, `app_router.dart:241-280`
- Color-only status signals (presence dot, status pills) need paired text — `friend_list_tile.dart:123`, `friend_detail_sheet.dart:53,76-80`
- `GestureDetector` home tiles bypass button semantics — swap to `InkWell`/`Semantics(button:)` (`action_buttons_section.dart:97-101`, `home_header_visibility.dart:63-65`)
- Haptics centralized for transfers (`transfer_feedback_service.dart`) but absent for tab switch/destructive confirms/copy

### 1.5 Copy quality (worst offenders)

1. Raw exceptions surfaced to users, ~30 sites (`detail: e.toString()`): `remote_share_request_accept.dart:46`, `friends_service_requests.dart:60,77,94`, `account_data_screen.dart:37,53`, `app_router.dart:187`, etc. → route all through `ErrorFeedbackMapper._cleanDetail` (`error_feedback.dart:199`)
2. `"Sign in to build your broadcast credentials."` — `show_qr_screen.dart:151`
3. `"${countLabel} ready | ${sizeLabel}"` pipe-as-prose — `transfer_action_buttons.dart:46`
4. Status strings doubling as UI copy (`'Waiting for sender...'`) — `remote_share_request_accept.dart:62,75`
5. Generic `"Please try again."` fallback verbatim 8+ times (login/signup/history/profile/privacy sheets)
6. `"Enable Status Bar Updates"` names mechanism not benefit — `promoted_notifications_banner.dart:83`
7. Fallback QR renders scannable-but-broken `'Zap://person?uid=unknown'` — `add_friend_screen.dart:173`
8. Friend-request success toast lands on Home, not Requests — `app_router.dart:185-190`
9. `"Device not ready"` shown when the device is fine and the lookup failed — `remote_share_request_accept.dart:9-11`
10. "Not enough storage" loops back into the same dialog without highlighting the folder row — `local_share_receiver_mixin.dart:136-143`, `remote_share_webrtc_accept.dart:113-128`

### 1.6 l10n reality

`AppLocalizations` is consumed **only by onboarding** (`onboarding_screen.dart:42,104,166`). Transfers, friends, history, app_shell, profile, auth and checklist are hardcoded English despite en+hi arb files existing. Decide deliberately: either commit to l10n (large mechanical pass, start with high-frequency flows) or remove the arb scaffolding to avoid false signals.

### 1.7 Top-5 quick wins

1. Confirmation dialog before "Delete file and history" (C1)
2. Humanize sizes in both accept dialogs (H1)
3. Tooltips/labels on the 4 unlabeled icon buttons
4. Fix "Nearby Devices" header + strip fake signal bars (C4)
5. Wire Profile ▸ Notifications to `NotificationSettingsSheet.show` + make "Report an Issue" a `mailto:` with prefilled diagnostics (C7, verified `profile_screen.dart:157-166` currently just copies email)

---

## Part 2 — Windows readiness

### 2.1 What works today

Runner exists (`windows/runner/*`, stock template). Registered plugins:
firebase_core/auth/database/firestore/remote_config, flutter_webrtc,
audioplayers, local_notifier, nsd_windows, url_launcher (+FFI:
flutter_local_notifications_windows, linked but unused)
(`windows/flutter/generated_plugins.cmake:5-24`).

Working: Firebase core/auth/RTDB/Firestore/RemoteConfig incl. flavors
(`firebase_options.dart:34-35,108-128`), remote/friend WebRTC transfers,
LAN-direct TCP send side, NSD/mDNS discovery (`lan_discovery_service.dart:45-50`),
offline-nearby UDP+HTTP transport (reusePort fallback
`offline_nearby_discovery_socket.dart:55-73`), device identity via
`windowsInfo.deviceId` (`device_service_registration.dart:37-41`), desktop
toasts (`notification_service_init.dart:27-41`), directory pickers, open/reveal
in Explorer, free-space preflight, desktop download dir.

### 2.2 Degraded / absent

| Item | Detail | Anchor |
|---|---|---|
| **Cloud Functions callables** | `cloud_functions` plugin absent from Windows registrant and has no Windows native impl → all `httpsCallable` calls suspect: TURN creds, transfer requests/sessions, friend requests/discovery, account delete/export. `docs/feature_compatibility_matrix.md:18` claims support — contradicted by registrant | grep inventory at `turn_credentials_service.dart:124`, `transfer_request_service_requests.dart:105-163`, `friends_service_discovery.dart:14,32` |
| **TURN relay** | Callable failure → null creds caught silently → direct P2P only; no user-visible degradation signal | `turn_credentials_service.dart:138-143,164-170` |
| Push (FCM) | `getToken()` skips desktop; listeners registered for other platforms only | `notification_service_token.dart:38-44`; `notification_service_init.dart:100-103` |
| QR scanning | `canScan` mobile-only → manual entry | `qr_module_manager.dart:33` |
| Video preview | No Windows impl → "Failed to play video" tile | `file_preview_video_widget.dart:30-47` |
| RTDB offline persistence | Mobile-only gate | `firebase_service_manager.dart:41-49` |
| Crashlytics / App Check | Gated off everywhere; no desktop telemetry sink | `main.dart:12`, `bootstrap.dart:23-40`, `capability_detector.dart:25-39` |
| Shorebird restart-to-apply | Native channel unimplemented → falls back to quit-the-window | `shorebird_service.dart:170-185`; `app_restart_io.dart:5-13` |
| App-update gate / background service / share-target | Android-guarded or absent on desktop | `app_update_action_executor.dart:35-38,62-74`; `background_service_initializer.dart:7`; `capability_detector.dart:66-70` |
| Desktop shell | Stock runner: no tray, single-instance mutex, window-state persistence, protocol handler/file-type registration | `windows/runner/main.cpp:27-39` |

### 2.3 Windows hardening checklist (ordered by value)

1. **Close the callable gap** — implement Cloud Function callables over direct HTTPS (REST + ID token, mirroring `functions_auth_guard.dart`) behind a conditional import, or ship a small native bridge. Unblocks TURN relay + friend request flow + email discovery on Windows. (`turn_credentials_service.dart:121-151`, `transfer_request_service*.dart`)
2. **Regenerate & audit plugin registrants** — clean-clone `flutter build windows`; resolve whether `path_provider/shared_preferences/device_info_plus/network_info_plus/file_picker` absence from registrants means pure-Dart FFI packages or stale checked-in registrants (`generated_plugins.cmake`).
3. **Free-space probe without process spawn** — replace per-preflight PowerShell spawn with `GetDiskFreeSpaceEx` via package:win32 (`storage_health_service.dart:106-123`).
4. **Shorebird UX** — hide update affordances when unavailable (`shorebird_service.dart:52-54`); replace quit-only restart with process relaunch (`:184`).
5. **Rich notifications** — adopt the already-linked `flutter_local_notifications_windows` for Accept/Decline actions parity with Android (`notification_service_init.dart:27-41`).
6. **Video preview** — media_kit or feature-hide the tile (`file_preview_video_widget.dart:30-47`).
7. **Desktop shell basics** — tray icon, single-instance mutex, window-state persistence, `.zap` protocol/file-type registration (`windows/runner/main.cpp`).
8. **Packaging CI + signing** — no Windows artifact pipeline exists (`deploy_android.yml`, `deploy_ios.yml` only); unsigned-exe SmartScreen reputation will block adoption regardless of app quality.
9. **Telemetry parity** — Crashlytics is off on desktop; add Sentry-or-callable sink (`capability_detector.dart:30-33`).
10. **Network resilience matrix** — UDP 41541 + mDNS + HTTP/TCP across Defender profiles, multi-NIC hosts, hotspot/AP-isolation; exercise reusePort fallback (`offline_nearby_discovery_socket.dart:55-73`); document in `docs/lan_nsd_verification.md`. Also verify `windowsInfo.deviceId` durability across rename/reinstall (`device_service_registration.dart:39`).

---

## Part 3 — Web: what re-enabling would take

**Decision context:** Web support was deliberately dropped (AGENTS.md; stub at
`lib/shared/services/system/shorebird/app_restart_stub.dart`; Vercel deploys a
separate Next.js marketing site under `website/`, not the Flutter app; no CI
workflow builds Flutter web). Residue confirms a mid-migration abandonment:
`web/firebase-messaging-sw.js:4-12` still points at old project
`unishare-sheersh`, placeholder VAPID key (`notification_service_token.dart:29-31`),
legacy hosting block in `firebase.json`. Re-enabling is feasible — the
conditional-import pattern already exists (`database/connection/{connection,native,web}.dart`,
three-way file saver `webrtc_manager.dart:26-28`) — but it is a project, not a flag flip.

### 3.1 Transport reality on web

Browsers cannot open raw sockets, UDP, or mDNS. Offline-nearby and LAN-direct
are permanently impossible on web. **Remote WebRTC (with mandatory TURN) is
the only viable transport**; flutter_webrtc's web support is solid and the
crypto path already has web branches (`webrtc_transfer_crypto_helpers.dart:31-39,91-102`).

### 3.2 Compile blockers (~46 files import dart:io/dart:isolate unconditionally)

| Group | Representative anchors |
|---|---|
| Offline-nearby transport (~30 files) | `HttpServer.bind` `offline_nearby_server.dart:6`; `HttpClient` ×6 (`offline_nearby_secure_upload.dart:9,57`, `offline_nearby_security_client.dart:12,45`); `RawDatagramSocket` `offline_nearby_discovery_socket.dart:48-72`; chunk File IO |
| LAN-direct TCP | `lan_direct_transport_service.dart:4,60,120` + 6 parts |
| NSD discovery | `lan_discovery_service.dart:3,8,225` |
| Isolates | `webrtc_chunk_cipher_pool.dart:2`, `webrtc_incremental_digest_isolate.dart:2`, `transfer_checksum.dart:3` |
| File-typed models/utilities | `shareable_file.dart:1`, `compression_utils.dart:1`, `file_type_utils.dart:1`, `{local,remote,friend}_share_workflow.dart:2`, `transfer_recovery_models.dart:31` |
| History/preview UI | `Image.file`/`VideoPlayerController.file` in `file_preview_*`, `history_file_icon.dart`, `past_activity_section.dart`, `file_details_screen.dart` |
| System services (runtime-guarded but compile-blocking) | `foreground_service_manager.dart`, `device_service.dart:3`, `permission_service.dart`, `storage_health_service.dart:2,110,126` + `history_file_actions_service.dart:1,72` (`Process.run`), `background_*` |

Note: `kIsWeb` runtime guards do NOT fix compilation; these need
conditional-import shells returning unsupported-capability impls (copy the
`connection.dart` pattern).

### 3.3 Workstreams to re-enable Web (ordered, scoped)

1. **Toolchain decision** — dart2js vs dart2wasm (residue suggests wasm-era intent: `web_file_saver_web.dart` uses `package:web`/`dart:js_interop`; int workaround comment `crypto_helpers.dart:98`). S (decision), M if wasm migration.
2. **Compile-green pass** — conditional-import shells for offline_nearby/lan_direct/lan_discovery; abstract `File` out of models/workflows. L (~40 files).
3. **Isolate replacement** — inline cipher/digest/checksum web paths (branches partially exist) or move to web workers. M.
4. **Firebase web runtime wiring** — real VAPID key, rewrite service worker for current project, ship `sqlite3.wasm` + drift worker, Auth popup-vs-redirect UX, RTDB websocket keepalive. M.
5. **Security review for web storage** (AGENTS.md hard constraint) — X25519 identity keys go to flutter_secure_storage (`secure_storage_service.dart:5-8`); web impl is not secure. Options: disable nearby identity persistence on web, scope to WebRTC-only, or accept ephemeral identities. **Do not weaken the crypto.** M.
6. **Product gating** — hide nearby/LAN surfaces on web (partial precedent: `receive_defaults_sheet_cards.dart:4-5`), document 4 GiB cap (`webrtc_manager_transfer_state.dart:20`), QR scan fallback. S-M.
7. **Hosting/CI restore** — clean up `firebase.json` legacy target, add web workflow, update README/.metadata. S.
8. **QA matrix + TURN dependency** — browsers mandate ICE/TURN behind symmetric NAT; verify coturn CORS/ports from browser origins (`docs/turn_hardening.md`); E2E Chrome/Firefox/Safari. M.

**Recommendation:** treat Web as opt-in roadmap item gated on workstream 1 +
a product decision; prioritize Part 2 (Windows) first since it is the declared
primary target and the fixes are incremental rather than architectural.

---

## Appendix — related dead-surface findings (from the feature audit, same session)

Dead code that intersects UX/platform decisions: empty `features/home|main|qr_share`
trees plus 29 more empty dirs; never-read 10-flag `TransferFeatureFlagsService`
(incl. misleading security flags); orphaned profile widgets
(`profile_screen_actions.dart`, `edit_name_dialog.dart`,
`account_deletion_confirm_dialog.dart`, devices/help/pairing sheets + helpers);
stale docs (`SCREENS.md` fiction, `unishare-mobile-design.md` claims GetX/iOS).
Full inventory in the PR-review conversation; recommend a deletion sweep before
any of the above workstreams so refinements don't land on dead files.

---

## Prod-readiness status (decisions this cycle, 2026-08-23)

- **Windows release pipeline: in progress.** `deploy_windows.yml` added —
  tag (`v*`) + manual trigger, unsigned `Zap-windows-x64.zip` artifact, signing
  hooks commented out pending cert secrets; QA gate in
  `windows_release_checklist.md`.
- **Desktop error log: added** (lib change owned by another agent this cycle).
- **App Check deliberately NOT enforced** until each app is registered in the
  Firebase console and its attestation provider verified:
  - Android: register the Android app in the console, enable Play Integrity,
    confirm integrity verdicts flow before flipping enforcement on.
  - Apple (iOS): register the iOS bundle ID with App Attest/DeviceCheck and
    verify attestations before enforcing.
  - Web: N/A — reCAPTCHA v1 Enterprise registration is not needed since web is
    dropped.
  - Risk of premature enforcement: any unregistered/unattested client gets its
    Firebase Auth/Firestore/RTDB/Functions calls rejected — a release-blocking
    outage that looks like a network bug. Leave enforcement off until every
    shipped platform passes verification.
- **Receiver-side retry: deferred.** Needs the receiver executor refactor;
  recovery-action mapping exists but has no receiver-side executor to invoke it.
- **Sender-authenticated key exchange: deferred** pending crypto design review
  (load-bearing nearby transport security per AGENTS.md — no changes without
  the review in `docs/security_audit_nearby_transport.md`).
