# Zap Feature Implementation Plan: Dynamic TURN Configuration via Firebase Functions

Consolidate TURN server URLs and time-windowed credentials into a single Firebase Function response. This eliminates the Firestore lookup at startup, resolves timeout issues, and enables zero-client-update TURN migrations.

> [!NOTE]
> **Codebase Search Confirmation**: We searched the codebase for references to `webrtc_turn`, `primaryUrls`, and `TurnCredentialsService`. All references are completely isolated within the WebRTC transfer module, meaning this change carries zero risk of breaking other features.

> [!NOTE]
> **Platform Update**: as of Phase 3, Web support is dropped. Focus is now exclusively on Android and Windows.

## Phase 1: Core UX & Reliability (Priority)
- [x] **Share Intent Integration**
    - [x] Add `receive_sharing_intent` dependency.
    - [x] Update `AndroidManifest.xml` with intent filters for sharing text, images, videos, and files.
    - [x] Update iOS `Info.plist` (Permissions added, Share Extension pending full setup but config started).
    - [x] Create `ShareService` to handle incoming intents.
    - [x] Navigate to `HomeScreen` or `TransferScreen` with selected files.
- [x] **Background Execution**
    - [x] Add `flutter_background_service` and `flutter_local_notifications`.
    - [x] Configure Android foreground service.
    - [x] Implement background keep-alive logic for `WebRTCManager`.
- [x] **Cross-User Sharing**
    - [x] Implement `TransferRequestService` for signaling user intent.
    - [x] Sync Accept/Reject status across all receiver devices.
    - [x] Establish WebRTC connection to specific accepting device.
    - [x] Implement Email-based user lookup (`user_directory` node).
    - [x] Add Forgot Password functionality.
- [x] **QR Code Pairing**
    - [x] Add `mobile_scanner` and `qr_flutter`.
    - [x] Add QR Code generation for Device ID/IP.
    - [x] Add QR Code scanner to `DeviceDiscoveryService`.
- [x] **Pause & Resume** (Chunking)
    - [x] Refactor `WebRTCManager` data channel handling.
    - [x] Implement chunk-based progress tracking. 
    - [x] Implement resume caching logic.

## Phase 2: Security & Privacy
- [x] **Granular Permissions**
    - [x] Update Android manifest for Android 13+ (`READ_MEDIA_IMAGES`, etc.).
    - [x] Update permission requesting logic in code.
- [ ] **E2EE Indicator**
    - [ ] UI update in `TransferScreen` / Dashboard to show "Encrypted" badge.
- [x] **Transfer History**
    - [x] Persist transfer logs (Drift SQLite).
    - [x] Create `HistoryScreen`.

## Phase 3: Polishing
- [ ] **Empty States**
    - [ ] Create reusable Empty State widget.
    - [ ] Integrate into History and Home screens.
- [ ] **Onboarding**
- [ ] **Dynamic Theming** (Material 3)

## Phase 4: Pro Features
- [x] **Multi-File Selection**
- [ ] **Device Status Dashboard**
- [ ] **Nudge Customization**
