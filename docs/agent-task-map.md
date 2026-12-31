# Zap task map — read only the relevant section

Paths are repository-relative. Start with one entry and its relevant tests;
service paths are follow-up locations, not a mandatory reading list. If a path
has moved, search its basename in `LIB_MINDMAP.md` and correct this map.

## Browser support / build / persistence

- Setup and limits: `docs/web_build.md`; build: `scripts/build_web.dart` and
  `scripts/prepare_web.dart`.
- Startup: `lib/app/bootstrap/bootstrap.dart`; Firebase options:
  `lib/shared/services/firebase/firebase_platform_options.dart`.
- Persistence: `lib/shared/database/connection/web.dart`, `web/drift_worker.dart`.
- Capabilities: `lib/shared/utils/capability_detector.dart` and
  `lib/shared/utils/platform_detector.dart`.
- Browser transfer regression:
  `test/features/transfers/shared/services/networking/webrtc/webrtc_browser_encrypted_workflow_test.dart`.
- File bytes/checksums: `lib/shared/models/shareable_file.dart` and
  `lib/shared/utils/transfer_checksum.dart`.
- Receive preparation: `lib/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart`,
  `lib/shared/services/system/storage/storage_health_service.dart`.

## QR sharing / scanning

- Entry: `lib/features/transfers/qr_share/services/qr_module_manager.dart`.
- UI: `lib/features/transfers/qr_share/screens/scan_screen.dart` and
  `lib/features/transfers/qr_share/screens/show_qr_screen.dart`.
- Scan debouncing: `lib/features/transfers/qr_share/services/scan_code_gate.dart`.
- Test: `test/features/transfers/qr_share/services/qr_module_manager_test.dart`.

## Remote sharing / recipient picker / WebRTC

- Workflow: `lib/features/transfers/remote_share/controllers/remote_share_workflow.dart`.
- Picker: `lib/features/transfers/remote_share/widgets/send_target_picker_sheet.dart`.
- Transport: `lib/features/transfers/shared/services/networking/webrtc/`.
- Encrypted LAN socket fast path for friends: `webrtc/lan/` (`webrtc_lan_handshake.dart`
  one-shot listener and dial, `webrtc_lan_frame_socket.dart` framing,
  `webrtc_lan_links.dart` ack window and fallback state, `webrtc_lan_sender.dart`,
  `webrtc_lan_receiver.dart`, `webrtc_lan_crypto.dart` manager parts); see §2.3
  of `docs/transfer_architecture_analysis.md`. Tests: `webrtc_lan_*_test.dart`.
- Runtime progress: `lib/features/transfers/remote_share/controllers/mixins/remote_share_runtime_mixin.dart`;
  failure/recovery regressions: `docs/transfer_architecture_analysis.md` section 7.
- Tests: `test/features/transfers/remote_share/` or
  `test/features/transfers/shared/services/networking/webrtc/`.
- Read same-prefix sender/receiver siblings when changing lifecycle logic.
  Architecture only: `docs/transfer_architecture_analysis.md`.

## Friend sharing / requests / sessions

- Entry: `lib/features/transfers/friend_share/controllers/friend_share_workflow.dart`.
- Runtime: `lib/features/transfers/friend_share/services/friend_share_runtime_service.dart`.
- Session services: `lib/features/transfers/shared/services/transfer/`.
- Tests: `test/features/transfers/friend_share/controllers/` and, when relevant,
  `test/features/transfers/shared/services/transfer/session/`.

## Local sharing / nearby discovery / LAN / hotspot

- Workflow: `lib/features/transfers/local_share/controllers/local_share_workflow.dart`.
- Discovery: `lib/features/transfers/shared/services/lan_discovery_service.dart`;
  nearby presence: `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_discovery*.dart`.
- Transports: `lib/features/transfers/shared/services/lan_direct_transport_service.dart`,
  `lib/features/transfers/shared/services/nearby_native_transport_service.dart`,
  `lib/features/transfers/shared/services/networking/offline_nearby/`.
- Nearby compat v3 streamed upload (one PUT `/nearby/upload-stream` per file,
  negotiated via `/nearby/capabilities`; v2 per-chunk `/nearby/upload` kept):
  frame codec `offline_nearby_stream_frames.dart`, sender
  `offline_nearby_secure_upload_stream.dart`, receiver
  `offline_nearby_receive_stream.dart`, test hooks `offline_nearby_stream_debug.dart`.
- Tests: `test/features/transfers/shared/services/networking/offline_nearby/`
  (`offline_nearby_stream_test.dart` + `offline_nearby_stream_harness.dart` run both ends over loopback);
  `test/features/transfers/shared/services/lan_direct_hosting_test.dart`.
- Security changes: first read `docs/security_audit_nearby_transport.md`.
  Discovery diagnosis: `docs/transfer_architecture_analysis.md` section 8.
  Retired cloud Nearby (server cleanup): `docs/transfer_architecture_analysis.md` section 9.

## Transport choice / shared transfer orchestration

- Entry: `lib/features/transfers/shared/services/smart_transfer_coordinator.dart`.
- Route selection: `lib/features/transfers/shared/services/smart_transfer_route_planner.dart`.
- Tests: `test/features/transfers/shared/services/smart_transfer_coordinator_test.dart`,
  `test/features/transfers/shared/services/smart_transfer_route_planner_test.dart`.
- Auto-mode regressions: `test/features/transfers/shared/services/smart_transfer_nearby_fallback_test.dart`
  and `test/features/transfers/shared/services/transfer/transport/lan_socket_probe_test.dart`.
- Fallback safety and selected-device regressions: `nearby_send_safety_test.dart`,
  `nearby_native_send_safety_test.dart`, `lan_socket_send_safety_test.dart`, and
  `recipient_device_preservation_test.dart` in the same transport test directory.
- Follow only the chosen transport/workflow dependency.

## File selection / composer

- Entry: `lib/features/transfers/file_selection/screens/file_selection_screen.dart`.
- Tests: `test/features/transfers/file_selection/`.
- Follow selection models/widgets before exploring networking.
- Picking/merging files: `remote_share/controllers/mixins/remote_share_picker_file_selection.dart`;
  folder scan with progress/cancel: `remote_share_picker_folder_scan.dart`
  (enumeration in `ShareableFile.fromDirectory`).
- Text/link composer: `lib/features/transfers/shared/widgets/text_share_composer.dart`;
  content validation and managed sources: `services/share/share_content_service.dart`.
  Typed metadata: `lib/shared/models/share_content_kind.dart`, recovery/history
  models and each existing transport's metadata header (unknown kinds are files).

## Receive policy / auto-accept / nearby request limits

- Receive defaults and destination: `lib/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart`.
- Auto-accept guard (risky extensions, >1 GiB, >50 files): `.../transfer/receive/auto_accept_guard.dart`;
  sender label sanitizing: `.../transfer/receive/sender_label.dart`.
- Nearby `/nearby/request` rate limits: `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_request_limiter.dart`.
- Tests: `test/features/transfers/shared/services/transfer/` and `.../networking/offline_nearby/`.

## History / resend / transfer proof

- Entry: `lib/features/transfers/history/controllers/history_feature_state.dart`.
- UI: `lib/features/transfers/history/screens/history_screen.dart`.
- Tests: `test/features/transfers/history/` and, for persistence/file actions,
  `test/shared/services/system/history/`.

## Friends / discovery / presence / blocking

- State: `lib/features/friends/controllers/friends_feature_state.dart`.
- Service: `lib/features/friends/services/friends/friends_service.dart`.
- Tests: `test/features/friends/`.
- Follow the relevant discovery/presence/requests/safety service sibling only.
- Person QR/link parsing: `lib/features/friends/models/person_link.dart`
  (scanned `zap://person` codes open add-friend; never auto-send).

## Telemetry consent

- Policy (default off; Analytics, Crashlytics, Performance): `lib/shared/services/system/analytics/telemetry_consent.dart`;
  applied in `lib/app/bootstrap/bootstrap.dart`.
- One-time card for existing users: `lib/features/app_shell/widgets/telemetry_consent_card.dart`.

## Authentication / sign-in / account gates

- Service: `lib/features/auth/services/auth/auth_service.dart`.
- UI: `lib/features/auth/screens/login_screen.dart`.
- Tests: `test/features/auth/`.

## Profile / settings / account data / onboarding

- Settings: `lib/features/profile/screens/settings_screen.dart`.
- Profile state: `lib/features/profile/controllers/profile_feature_state.dart`.
- Account deletion/export: `lib/features/profile/services/`.
- Onboarding: `lib/features/onboarding/screens/onboarding_screen.dart`.
- Existing profile tests: `test/features/profile/`.

## App shell / navigation / startup

- UI: `lib/features/app_shell/screens/main_screen.dart`.
- Desktop sidebar/resizing: `lib/features/app_shell/widgets/main_screen_navigation.dart`,
  `test/features/app_shell/screens/main_screen_rendering_test.dart`; see `docs/maintainability_guardrails.md` (layout rules).
- Router: `lib/app/providers/app_router.dart`; routes: `lib/app/routes/app_routes.dart`.
- Tests: `test/features/app_shell/`, `test/app/routes/`, `test/app/background/`.
- Open bootstrap/providers only for startup or dependency-registration issues.
- Launch splash (brand colour with Zap's lockup, a beat and signal rings
  while loading, zoom-through hand-off):
  native screens in `android/app/src/main/res` (launch theme,
  `values*-v31` for Android 12+), `ios/Runner/Base.lproj/LaunchScreen.storyboard`
  and `web/index.html`; Flutter side `lib/shared/widgets/feedback/launch_splash.dart`
  and `launch_splash_handoff.dart`
  (shown by `AuthWrapper`). Images: `scripts/build_splash_assets.py`.
  Tests: `test/shared/widgets/feedback/launch_splash_test.dart`.
- Windows tray/launch intake: `lib/shared/services/system/desktop/desktop_integration_service.dart`,
  `lib/features/app_shell/controllers/desktop_shell_controller.dart`, and
  `windows/runner/desktop_integration.*` / `desktop_registration.*`.
- Active transfer protection: `lib/shared/services/device/foreground_service_manager.dart`;
  Android timeout callback: `android/app/src/main/kotlin/com/sheersh/zap/ZapForegroundService.kt`.

## Theme / reusable UI / shared state / data

- Theme: `lib/app/theme/`; components: `lib/core/`, `lib/shared/widgets/`.
- Shared UI state: `lib/shared/state/zap_ui.dart`.
- Database: `lib/shared/database/database.dart`; owning services:
  `lib/shared/services/` and `lib/shared/database/tables/`.
- Tests: `test/app/theme/`, `test/core/widgets/`, `test/shared/`.
- Search the specific component/service symbol first. Never read generated Drift
  files. Check consumers when changing a shared contract.
- English/Hindi: `lib/l10n/app_en.arb`, `app_hi.arb`, `app_copy.dart` and
  `lib/shared/services/system/locale/locale_service.dart`. After catalog edits run
  `dart run scripts/generate_app_copy.dart` and `flutter gen-l10n`.

## Cloud functions / platform configuration / releases

- Cloud functions: `functions/social_nudge/` (entry `src/index.ts`); run its `npm test`;
  `npm run test:rules` runs the security-rules tests (needs Firebase emulators).
  Per-uid callable rate limits: `src/callable_rate_limit.ts` (+ `callable_rate_limits.test.ts`);
  nearby network-hint limits: `src/nearby_limits.ts`.
- Rules/config at repo root: `firestore.rules`, `database.rules.json`, `firebase.json`.
- Platform work: start in `android/` or `windows/` with the named file/error.
- Desktop releases: `docs/windows_release_checklist.md`, `docs/macos_build.md`.
- Desktop updater: `lib/shared/services/system/app_update/desktop_update_*.dart`;
  composition: `lib/app/bootstrap/desktop_updates.dart`; settings:
  `lib/features/profile/widgets/settings/desktop_update_settings_card.dart`.
- Desktop installer/feed: `windows/packaging/zap.iss`, `scripts/windows_release.py`,
  `.github/workflows/deploy_windows.yml`; tests: `test/shared/services/system/app_update/`,
  `test/scripts/windows_release_test.py`.
- macOS runner/updater: `macos/Runner/`; Dart bridge:
  `lib/shared/services/system/desktop/macos_desktop_service.dart`; packaging:
  `scripts/build_macos.py`, `scripts/macos_keychain_compat.py`,
  `scripts/package_macos_release.py`; tests: `test/scripts/macos_updater_test.py`.
- Setup/Firebase wiring only: relevant section of `README.md`.
