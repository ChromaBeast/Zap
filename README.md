# Zap

Zap is a Flutter file-sharing app built around three transfer paths:

- remote sharing over Firebase-signaled WebRTC
- friend-based sharing with request/session controls
- secure offline nearby sharing over the same local network or hotspot

The app includes batch transfer flows, folder preservation, duplicate-name handling, integrity checks, persistent history, and restart-safe recovery for interrupted transfers.

## Project Status

This repository is in active development.

- Core transfer flows are implemented.
- Primary native targets are **Android** and **Windows**, with a native **macOS** runner and universal DMG (Mac device QA remains).
- **Web** supports sign-in, friends, and account-based file sharing with Zap apps. Browsers provide access on desktop and mobile operating systems; native Bluetooth/hotspot discovery and background transfers are unavailable in the browser.
- The iOS runner is under development; see [iOS build setup](docs/ios_build.md).
- Pull request CI (Flutter 3.50.1) runs guardrail scripts, `flutter analyze lib`, the Rust crypto tests, the bundled Flutter test suite with a coverage threshold, an Android debug build, a macOS build, browser checks, and Cloud Functions tests. Jobs only run when their area changes; see [Continuous Integration](#continuous-integration).
- `dart run scripts/check_dart_code_size.dart` enforces the handwritten Dart size guardrail (80-line functions, 600-line files, one public component per file over 400 lines, no tiny `part` files).
- Firebase Cloud Function unit tests are located under [functions/social_nudge/src/](functions/social_nudge/src/) (e.g. `*.test.ts` files).
- The Flutter app has a checked-in `test/` suite, but broader `integration_test/` coverage is still needed.
- Real-device QA is required before calling the app production-ready.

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
| App / State Management | Flutter, [Riverpod](https://pub.dev/packages/flutter_riverpod), custom `Zap` Dependency Injection locator |
| Routing | [GoRouter](https://pub.dev/packages/go_router) with custom Zap navigation overlays |
| Persistence | [Drift](https://pub.dev/packages/drift) (SQLite), [GetStorage](https://pub.dev/packages/get_storage) |
| Remote auth/signaling | Firebase Auth, Realtime Database, Firestore, Cloud Functions |
| Remote transport | `flutter_webrtc` |
| Offline nearby | UDP peer discovery (via NSD/Network Service Discovery) + local HTTP transport wrapped in app-layer encrypted sessions |
| Files | `file_picker`, `path_provider`, `share_plus`, `share_handler` |
| Security | `crypto`, `cryptography` (X25519, AES-GCM) |
| Updates | Shorebird |

## Repository Layout

```text
lib/
  app/                   bootstrap, routing configuration, global providers, and app-wide state
  core/                  core design system (theme, motion) and reusable atomic widgets
  shared/                reusable models, repositories, database definitions (Drift), and utility services
  features/              feature-owned screens, widgets, controllers, and services (auth, transfers, friends, etc.)
scripts/                 repo maintenance and reporting scripts
functions/social_nudge/  Firebase Cloud Functions codebase
assets/                  app assets (fonts, icons, avatars, etc.)
public_privacy/          static privacy page for Firebase Hosting
android/ ios/ macos/     Native platform runners
windows/ web/            Windows runner and browser build
```

## Getting Started

### Prerequisites

- Flutter stable
- Dart SDK 3.x
- Node.js 22
- Firebase CLI
- FlutterFire CLI
- JDK 17 for Android builds
- Android Studio and/or Visual Studio depending on your target platform (Android / Windows)

### 1. Install app dependencies

```bash
flutter pub get
```

If you change the Drift schema or any generated files, run the generator:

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
```

### 5. Build on Windows

Windows is a primary target. Building or running it locally requires Visual Studio with the **Desktop development with C++** workload (MSVC, CMake, Windows SDK) — see [Visual Studio installation guidance](https://docs.flutter.dev/get-started/install/windows/desktop).

```bash
flutter run -d windows
flutter build windows --release
```

The developer build lands in `build/windows/x64/runner/Release`. CI packages a per-user Windows installer and Ed25519-signed update feed published as [releases of this repository](https://github.com/ChromaBeast/Zap/releases). Settings offers manual checks, startup notifications, or automatic startup installation after active transfers finish. Authenticode signing is optional and requires certificate secrets. See [Windows releases and updates](docs/windows_release_checklist.md) for repository setup, publishing and validation.

### 6. Build on macOS

Build a native universal `Zap.app` with Xcode and `python3 scripts/build_macos.py` (required for free Mac credential storage), then package a free ad-hoc signed DMG with `python3 scripts/package_macos_release.py`. macOS offers the same update preferences as Windows. Downloaded free builds can require first-launch approval; Developer ID signing/notarization is optional. See [macOS build and update instructions](docs/macos_build.md) for the configured build command, permissions and remaining device QA.

### 7. Build for browsers

Follow [browser build and Firebase setup](docs/web_build.md), then build with:

```bash
dart run scripts/build_web.dart --dart-define-from-file=/absolute/path/firebase-web.json
```

Serve the complete `build/web/` output over HTTPS in production. Keep the tab open during transfers; received files use browser downloads. Native iOS and Linux support still require their own build and device validation.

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

## Deployment & Distribution Workflows

The repository includes structured workflow guides under `.agent/workflows/` for configuring and deploying builds:

- **Configure Firebase App Distribution**: Run the one-time setup guide at [config-distribute-apk.md](.agent/workflows/config-distribute-apk.md) to initialize tester groups.
- **Distribute Development Build**: Build and distribute a dev-flavored APK by following [distribute-dev-apk.md](.agent/workflows/distribute-dev-apk.md).
- **Distribute Production Build**: Build and distribute a prod-flavored APK by following [distribute-prod-apk.md](.agent/workflows/distribute-prod-apk.md).

## Development & Verification

- The app uses **Riverpod** for reactive state/providers and **GoRouter** for routing, integrated with a custom `Zap` locator/navigation facade.
- Transfer and history data are persisted with Drift.
- Handwritten Dart is sized for readability (enforced by CI): functions and methods at most 80 lines, files at most 600 lines, files over 400 lines hold a single public component, and `part` files are at least 40 lines. Functions that predate the rule are tracked in `scripts/code_size_baseline.json` and may only shrink.
- To verify all constraints locally before creating a PR, run the following:

```bash
# Guardrails: code size, locator usage, empty catch blocks
dart run scripts/check_dart_code_size.dart
dart run scripts/check_zap_locator_usage.dart
dart run scripts/check_empty_catches.dart

# Analyze Flutter code
flutter analyze lib

# Run Flutter tests
flutter test

# Run Cloud Function unit tests
cd functions/social_nudge && npm test && cd ../..
```

### Continuous Integration

GitHub Actions workflows live in [.github/workflows/](.github/workflows/):

- **[Pull Request Checks](.github/workflows/pr_checks.yml)** runs on pull requests and pushes to `main` (docs-only and Markdown-only changes are skipped). A path filter runs only the jobs a change can affect:
  - *Analyze, Test, and Guardrails*: code-size, locator and empty-catch checks, `flutter analyze lib`, Rust `zap_crypto` tests, the bundled Flutter test suite with coverage, and `scripts/check_coverage.dart`.
  - *Android debug build*: a dev-flavor arm64 APK, checking the Rust crypto library is packaged.
  - *macOS app bundles Rust crypto*: builds the macOS app and verifies the embedded native library.
  - *Browser transfers and compilation*: `flutter test --platform chrome` and `flutter build web`.
  - *Cloud Functions and Security Rules*: type-check, unit tests, and Firestore/RTDB security-rules tests against the Firebase emulators.
- **[Deploy Android to Internal Track](.github/workflows/deploy_android.yml)** runs on `v*` tags or manually, and ships a signed build to the Google Play internal track with Fastlane.
- **[Deploy Desktop Artifacts](.github/workflows/deploy_windows.yml)** runs on `v*` tags or manually. It validates the codebase, then publishes a Windows installer and a universal macOS DMG, each with a signed update feed, to a draft GitHub release.

## Contributing

Contributions are welcome, but keep changes coherent and reviewable.

- Open an issue before large feature work.
- Keep functions short and files cohesive; `dart run scripts/check_dart_code_size.dart` explains any limit you hit.
- Run the full verification suite (guardrail scripts, analyze, test) before opening a PR.
- Run `npm test` inside `functions/social_nudge` when changing Cloud Functions.
- Do not commit secrets, keystores, or personal Firebase credentials.

## Known Gaps

- The Flutter app still needs broader widget and integration coverage across the main transfer flows.
- The app still needs broader release-build device QA across Android, Windows and macOS.
- Nearby transport is secured at the application layer, but the overall threat model should still be reviewed before sensitive or large-scale deployment.

## License

This project is licensed under the MIT License. See `LICENSE`.
