# UniShare

UniShare is a Flutter file-sharing app built around three transfer paths:

- remote sharing over Firebase-signaled WebRTC
- friend-based sharing with request/session controls
- secure offline nearby sharing over the same local network or hotspot

The app includes batch transfer flows, folder preservation, duplicate-name handling, integrity checks, persistent history, and restart-safe recovery for interrupted transfers.

## Project Status

This repository is in active development.

- Core transfer flows are implemented.
- Pull request CI runs `flutter analyze lib`, `flutter test`, and `dart run scripts/check_dart_file_lengths.dart`.
- `flutter analyze lib` is expected to pass locally.
- `dart run scripts/check_dart_file_lengths.dart` enforces the handwritten Dart 200-line guardrail.
- Firebase Cloud Function tests exist under `functions/social_nudge/src/index.test.ts`.
- The Flutter app has a checked-in `test/` suite, but broader `integration_test/` coverage is still needed.
- Real-device QA is still required before calling the app production-ready.

## Features

- Remote device-to-device file transfer using Firebase + WebRTC
- Friend-based sending and request acceptance flows
- Secure offline nearby mode with local discovery, verification code pairing, X25519 identity keys, and AES-GCM encrypted payloads
- File and folder transfer with relative-path preservation
- Receiver-side destination selection and duplicate handling (`keep both`, `replace`, `skip`)
- Receiver-side storage preflight and checksum verification
- Persistent transfer history with open, reveal, resend, remove, and delete actions
- Durable retry and recovery for interrupted transfers
- QR-based share flows

## Architecture

| Area | Stack |
| --- | --- |
| App | Flutter, GetX |
| Persistence | Drift, GetStorage |
| Remote auth/signaling | Firebase Auth, Realtime Database, Firestore, Cloud Functions |
| Remote transport | `flutter_webrtc` |
| Offline nearby | UDP peer discovery + local HTTP transport wrapped in app-layer encrypted sessions |
| Files | `file_picker`, `path_provider`, `share_plus` |
| Security | `crypto`, `cryptography` |
| Updates | Shorebird |

## Repository Layout

```text
lib/
  app/                   bootstrap, routing, theme, and app-wide bindings
  shared/                reusable widgets, utils, and generic services/models
  features/              feature-owned UI, bindings, controllers, and services
scripts/                 repo maintenance and reporting scripts
functions/social_nudge/  Firebase Cloud Functions codebase
assets/                  app assets
public_privacy/          static privacy page for Firebase Hosting
android/ ios/ web/ windows/
```

## Getting Started

### Prerequisites

- Flutter stable
- Dart SDK 3.x
- Node.js 22
- Firebase CLI
- FlutterFire CLI
- JDK 17 for Android builds
- Android Studio and/or Xcode depending on your target platform

### 1. Install app dependencies

```bash
flutter pub get
```

If you change Drift schema or generated files:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 2. Create and wire your Firebase project

This repo already contains Firebase configuration from the original project. For your own deployment, replace it with your project configuration.

1. Create a Firebase project.
2. Enable the products you need:
   - Authentication
   - Realtime Database
   - Cloud Firestore
   - Cloud Functions
   - Firebase Hosting if you want the privacy page or web deploy
   - Cloud Messaging / App Check if you plan to use those services in your release setup
3. Run FlutterFire:

```bash
flutterfire configure
```

4. Review and replace:
   - `lib/firebase_options.dart`
   - `android/app/google-services.json`
   - iOS Firebase plist if you target iOS

5. Deploy database and Firestore rules from the repo root:

```bash
firebase deploy --only firestore:rules,database
```

### 3. Install and deploy Cloud Functions

The `functions/social_nudge` codebase contains transfer-request/session callables plus social-nudge and access-control helpers.

```bash
cd functions/social_nudge
npm install
npm run build
npm test
npm run deploy
```

### 4. Run the app

```bash
flutter run
```

Examples:

```bash
flutter run -d android
flutter run -d windows
flutter run -d chrome
```

## Transfer Modes

### Remote / Friend Share

Uses Firebase-backed discovery, access checks, request/session creation, and WebRTC transport for direct transfer.

### Offline Nearby

Uses local UDP presence broadcasts and a local HTTP server on the same network or hotspot. Session establishment is protected with:

- long-lived X25519 device identity keys
- per-session encrypted payloads
- verification-code confirmation on both devices
- checksum validation before marking files complete

This mode is offline in the sense that it does not require Firebase signaling for discovery or transfer, but it is not a native Bluetooth or Wi-Fi Direct implementation.

## Development Notes

- The app uses GetX for routing, bindings, and controller lifecycle.
- Transfer and history data are persisted with Drift.
- Non-generated production source files are expected to stay at or under 200 LOC.
- Run `dart run scripts/check_dart_file_lengths.dart` before opening a PR.
- The checked-in GitHub Actions workflows include a PR validation job and an Android internal deployment job.

## Contributing

Contributions are welcome, but keep changes coherent and reviewable.

- Open an issue before large feature work.
- Keep non-generated production source files under the 200 LOC rule used in this repo.
- Run `flutter analyze lib` before opening a PR.
- Run `flutter test` before opening a PR.
- Run `dart run scripts/check_dart_file_lengths.dart` before opening a PR.
- Run `npm test` inside `functions/social_nudge` when changing Cloud Functions.
- Do not commit secrets, keystores, or personal Firebase credentials.

## Known Gaps

- The Flutter app still needs broader widget and integration coverage across the main transfer flows.
- The app still needs broader release-build device QA across Android, iOS, and nearby/offline scenarios.
- Nearby transport is secured at the application layer, but the overall threat model should still be reviewed before sensitive or large-scale deployment.

## License

This project is licensed under the MIT License. See `LICENSE`.
