# Zap Feature Compatibility Matrix

Reviewed: 2026-12-12 (hand-verified against code; see notes column for mechanisms).

This file is hand-maintained and is the only copy. Do not run `scripts/generate_feature_matrix.dart`: its data (`scripts/src/feature_matrix/data.dart`) covers 22 features with generic notes and would overwrite this file and recreate an outdated JSON.

## Legend

- Supported
- Platform-Specific
- Unsupported

## Feature Matrix

| Feature | Android | iOS | Windows | Notes |
| --- | --- | --- | --- | --- |
| Firebase Auth | Supported | Supported | Supported | Android: Firebase Authentication is fully supported.; iOS: Firebase Authentication is fully supported.; Windows: Firebase Authentication is fully supported. |
| Firebase Realtime Database | Supported | Supported | Platform-Specific | Android: Full support with offline persistence enabled.; iOS: Full support with offline persistence enabled.; Windows: Supported, but offline persistence is unavailable on Windows (online-only). |
| Firebase Firestore | Supported | Supported | Supported | Android: Firestore is fully supported.; iOS: Firestore is fully supported.; Windows: Firestore is fully supported. |
| Firebase Functions | Supported | Supported | Supported | Android/iOS: cloud_functions plugin.; Windows: No native plugin — calls route over the gen-1 callable HTTP protocol via lib/shared/services/system/cloud_functions/ (Bearer ID token when signed in; region/project hardcoded to us-central1/zap-by-sheersh). |
| Firebase Messaging | Supported | Supported | Unsupported | Android: FCM works with background notifications.; iOS: FCM works through APNs integration.; Windows: getToken() skipped; device advertises null token; in-app status updates are the fallback. |
| Firebase App Check | Supported | Supported | Unsupported | Android: Play Integrity; iOS: App Attest with DeviceCheck fallback (`CapabilityDetector.hasFirebaseAppCheckSupport` is mobile only). Windows, macOS and web skip it. Server runs `APP_CHECK_MODE=monitor` (log only, never rejects); see docs/release_and_ops.md#app-check. |
| WebRTC P2P Connections | Supported | Supported | Supported | Android: Peer-to-peer connections work normally.; iOS: Peer-to-peer connections work normally.; Windows: May require a firewall approval on first use. |
| WebRTC File Transfer | Supported | Supported | Supported | Android: File transfer works across supported platforms.; iOS: File transfer works across supported platforms.; Windows: File transfer works across supported platforms. Sending to friends over the internet is capped at 2 GiB per file (`friendInternetSendLimitBytes` in lib/shared/models/transfer_limits.dart); native receive ceiling is 100 GB; web receive buffer is 128 MiB. |
| QR Code Scanning | Supported | Supported | Platform-Specific | Android/iOS: camera scanning via mobile_scanner.; Windows: /scan-qr renders manual code entry as the primary surface (no dead camera view). |
| QR Code Generation | Supported | Supported | Supported | qr_flutter renders identically on all platforms; copy-to-clipboard fallback exists. |
| File Picker | Supported | Supported | Supported | Android: Scoped storage is supported for modern Android APIs.; iOS: Document picker works inside the app sandbox.; Windows: The native Windows file picker is used. Default save-location PICKER is desktop-only — mobile uses managed folders. |
| Share Handler | Supported | Platform-Specific | Unsupported | Android: share intents supported.; iOS: no share extension target in the Xcode project yet (backlog), so only in-app sharing works.; Windows: NO OS share-target intake and no fallback implemented (share_service.dart early-returns). |
| File Path Handling | Supported | Supported | Supported | Android: Content and file URI paths are handled.; iOS: Sandbox paths are handled correctly.; Windows: Windows and UNC paths are handled correctly. |
| Local Notifications | Supported | Supported | Supported | Android/iOS: flutter_local_notifications.; Windows: local_notifier toasts (tap-through only — no action buttons yet; FLN-windows FFI plugin linked but unused). |
| Push Notifications | Supported | Supported | Unsupported | Android: FCM background handling.; iOS: APNs delivery.; Windows: in-app status updates replace push. |
| Camera Permission | Supported | Supported | Unsupported | Android/iOS: runtime request before scanning.; Windows: no camera path exists by design — manual entry instead. |
| Storage Permission | Platform-Specific | Supported | Unsupported | Android: READ_MEDIA_* on API 33+, legacy below.; iOS: photos/storage requested when the checklist asks.; Windows: pickers avoid storage permission. |
| Notification Permission | Platform-Specific | Supported | Unsupported | Android: POST_NOTIFICATIONS required on 13+.; iOS: runtime request.; Windows: not required. |
| Local Database (Drift) | Supported | Supported | Supported | SQLite via native bindings on all platforms. |
| Database Migrations | Supported | Supported | Supported | Migrations run consistently across platforms. |
| Device Info | Supported | Supported | Supported | Available on all platforms (windowsInfo.deviceId durability unverified across OS reinstall). |
| Network Info | Supported | Supported | Supported | IP/local-prefix capture available; web branch is dropped-platform residue. |
| Nearby Offline Transfer (UDP + HTTP) | Supported | Supported | Supported | RawDatagramSocket presence + HttpServer chunk transfer; Android multicast lock; reusePort fallback on desktop. Impossible on web (dart:io). |
| NSD/mDNS Discovery | Supported | Supported | Supported | nsd + nsd_windows registered; Linux excluded from supported set despite plugin availability. |
| LAN-Direct TCP Transfer | Supported | Supported | Supported | Same-LAN gated; Windows policy: send + host allowed, receive over WebRTC. Hosting failure clears advertisement silently today. |
| TURN Relay Credentials | Supported | Supported | Supported | Plugin on Android/iOS; REST gateway fallback on desktop. Failure falls back to cached-or-null creds silently; a one-shot system notice ('Direct connections only') is emitted per session. |
| Crashlytics | Supported | Supported | Platform-Specific | Mobile only, and only after the user opts in to usage data (`TelemetryConsent`, default off). Windows compensates with a local rotating zap-error.log (no telemetry egress); see DesktopErrorLog. |
| Background Transfer Service | Supported | Platform-Specific | Unsupported | Android: foreground service.; iOS: never started; ~30 s background budget warning shown for large files.; Windows: early return, no background receive. |
| Video Preview | Supported | Supported | Unsupported | video_player has no Windows implementation; preview degrades to an error tile after attempting playback. |
| Audio Preview | Supported | Supported | Supported | audioplayers incl. Windows registrant. |
| In-App Update Flow | Supported | Platform-Specific | Unsupported | Android: Play immediate/flexible updates.; iOS: store-link only.; Windows: 'other' target has no store URI — a forced minVersion block there would surface an action-less message (latent bug if ever configured). |
| Shorebird CodePush Patches | Supported | Platform-Specific | Platform-Specific | Patch download/check applies cross-platform where Shorebird is embedded; restart-to-apply uses the native channel on Android, else closes the app window. |

## Summary

Total features analyzed: 32

### Platform Support Summary

- Android: 30/32 fully supported
- iOS: 28/32 fully supported
- Windows: 18/32 fully supported

### Other platforms (not columns above)

- macOS: a runner exists in `macos/` (see docs/macos_build.md); not audited per feature here.
- Web: sign-in, friends and file sharing only; native nearby discovery and background transfers are unavailable (see docs/web_build.md).

### Audit footnotes

- `windows/flutter/generated_plugins.cmake` checked into git is STALE vs the real `.flutter-plugins-dependencies` manifest (omits device_info_plus, network_info_plus, package_info_plus, path_provider_windows, shared_preferences_windows, windows_file_picker). Harmless at build time (CI regenerates), misleading for audits — prefer `.flutter-plugins-dependencies`.
- Cloud Functions REST gateway assumes gen-1 onCall protocol; re-verify if functions migrate to v2 or change region/project.
