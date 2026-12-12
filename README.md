# Zap

Zap is a Flutter file-sharing app built around three transfer paths:

- remote sharing over Firebase-signaled WebRTC
- friend-based sharing with request/session controls
- secure offline nearby sharing over the same local network or hotspot

The app includes batch transfer flows, folder preservation, duplicate-name handling, integrity checks, persistent history, and restart-safe recovery for interrupted transfers.

## Project Status

Current version: **1.0.91+102** (released 2026-12-12). Zap is a pre-release
product in alpha testing; real-device QA is still required before a production
rollout.

| Platform | Status |
| --- | --- |
| Android | Primary target. Distributed through Google Play (closed-testing alpha); no production track yet. |
| Windows | Primary target. Installer and signed update feed on [GitHub Releases](https://github.com/ChromaBeast/Zap/releases). The installer is currently unsigned (SmartScreen warning). |
| macOS | Universal ad-hoc signed DMG with a signed update feed on GitHub Releases. Mac device QA remains. See [macOS build](docs/macos_build.md). |
| Web | Limited: sign-in, friends and account-based sharing with Zap apps. No native nearby discovery or background transfers. See [web build](docs/web_build.md). |
| iOS | Not ready. The runner compiles, but there is no device QA, push setup or release. See [iOS runner](docs/ios_build.md). |

Per-feature platform support is in the [feature compatibility matrix](docs/feature_compatibility_matrix.md).
Open work and owner-only release steps are tracked in [audit_2027_progress.md](docs/audit_2027_progress.md).

Pull request CI uses Flutter 3.50.1 and only runs the jobs a change affects;
see [Continuous Integration](#continuous-integration). Test coverage is a
checked-in `test/` suite plus a few `integration_test/` files; broader
integration coverage is still needed.

## Features

- Remote device-to-device file transfer using Firebase signaling + WebRTC
- Friend-based sending with request, accept and session controls
- Offline nearby mode over the same Wi-Fi or hotspot: local discovery, verification-code pairing, X25519 identity keys, AES-GCM encrypted payloads
- File and folder transfer with relative-path preservation
- Receiver-side destination selection and duplicate handling (`keep both`, `replace`, `skip`), storage preflight and checksum verification
- Safe receive defaults: auto-accept is off by default and guarded against risky extensions, very large transfers and many files
- Persistent transfer history with open, reveal, resend, remove and delete actions; durable retry and recovery for interrupted transfers
- QR-based share and add-friend flows
- Telemetry (Analytics, Crashlytics, Performance) is opt-in and off by default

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
| Security | `crypto`, `cryptography` (X25519, AES-GCM); Rust `native/zap_crypto` for native AES-GCM chunk encryption |
| Updates | Shorebird patches; Play in-app updates (Android); signed update feeds (Windows, macOS) |

## Repository Layout

```text
lib/
  app/                   bootstrap, routing configuration, global providers, and app-wide state
  core/                  core design system (theme, motion) and reusable atomic widgets
  shared/                reusable models, repositories, database definitions (Drift), and utility services
  features/              feature-owned screens, widgets, controllers, and services (auth, transfers, friends, etc.)
test/ integration_test/  Flutter tests
native/zap_crypto/       Rust crypto library bundled into native builds
scripts/                 guardrail checks, build/release and maintenance scripts
functions/social_nudge/  Firebase Cloud Functions (TypeScript) and rules tests
website/                 Next.js marketing site, privacy and account-deletion pages
docs/                    guides and references (see Documentation)
assets/                  app assets (fonts, icons, avatars, etc.)
public_privacy/          static privacy page for Firebase Hosting
android/ ios/ macos/     Native platform runners
windows/ web/            Windows runner and browser build
```

## Getting Started

### Prerequisites

- Flutter 3.50.1 (the version CI uses; Dart SDK `>=3.0.0 <4.0.0`)
- Rust toolchain (`rustup`); native builds compile `native/zap_crypto`
- Node.js 22 (Cloud Functions); Bun for the website workspace
- Firebase CLI and FlutterFire CLI
- JDK 17 for Android builds
- Android Studio, Visual Studio (C++ desktop workload) or Xcode, depending on target

### 1. Install app dependencies

```bash
flutter pub get
```

If you change the Drift schema or any generated files, run the generator:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 2. Create and wire your Firebase project

The checked-in Firebase configuration belongs to the maintainers' project (`zap-by-sheersh`). For your own deployment, replace it with your project configuration.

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
   - `android/app/src/dev/google-services.json` and `android/app/src/prod/google-services.json` (one per Android flavor)
   - `ios/Runner/GoogleService-Info.plist` if you target iOS (not checked in)

5. Deploy database and Firestore rules from the repo root:

```bash
firebase deploy --only firestore:rules,database
```

### 3. Install and deploy Cloud Functions

The `functions/social_nudge` codebase contains transfer-request/session, friend, handle and account callables with per-user rate limits, plus social-nudge and access-control helpers.

```bash
cd functions/social_nudge
npm install
npm run build
npm test
npm run test:rules   # Firestore/RTDB rules tests; needs the Firebase emulators
npm run deploy
```

### 4. Run the app

Android has `dev` and `prod` flavors, so pass one:

```bash
flutter run --flavor dev -d android
flutter run -d windows
```

The marketing website is a separate Next.js workspace: `bun run dev:website` from the repo root.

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

Serve the complete `build/web/` output over HTTPS in production. Keep the tab open during transfers; received files use browser downloads. iOS is not release-ready and Linux is not a supported target.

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

- Tag a `v*` release to trigger the Android (Play internal track) and desktop (GitHub release) workflows; see [Continuous Integration](#continuous-integration) and [release_and_ops.md](docs/release_and_ops.md).
- Step-by-step guides for Firebase App Distribution and AAB builds live in [`.agent/workflows/`](.agent/workflows/): [config-distribute-apk.md](.agent/workflows/config-distribute-apk.md), [distribute-dev-apk.md](.agent/workflows/distribute-dev-apk.md), [distribute-prod-apk.md](.agent/workflows/distribute-prod-apk.md), [build-prod-aab.md](.agent/workflows/build-prod-aab.md).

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

# Run Flutter tests (CI uses the bundled form described in AGENTS.md)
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

## Documentation

- **Product and QA:** [Tester guide](docs/TESTER_GUIDE.md), [feature compatibility matrix](docs/feature_compatibility_matrix.md)
- **Release and ops:** [Release and operations](docs/release_and_ops.md) (pipeline, backend deploy, App Check, TURN, owner checklist, rollback), [Windows releases](docs/windows_release_checklist.md), [macOS build](docs/macos_build.md), [web build](docs/web_build.md), [iOS runner](docs/ios_build.md)
- **Architecture and security:** [Transfer architecture](docs/transfer_architecture_analysis.md) (routes, reliability, route UX, LAN verification runbook), [security model](docs/security_audit_nearby_transport.md) (nearby transport, local data at rest, WebRTC crypto), [maintainability guardrails](docs/maintainability_guardrails.md) (checks, Riverpod migration, desktop layout rules)
- **Agent guides:** [AGENTS.md](AGENTS.md), [task map](docs/agent-task-map.md), [harness setup and handoff template](docs/agent-harness-setup.md), [audit status and open items](docs/audit_2027_progress.md)

## Contributing

Contributions are welcome, but keep changes coherent and reviewable.

- Open an issue before large feature work.
- Keep functions short and files cohesive; `dart run scripts/check_dart_code_size.dart` explains any limit you hit.
- Run the full verification suite (guardrail scripts, analyze, test) before opening a PR.
- Run `npm test` inside `functions/social_nudge` when changing Cloud Functions.
- Do not commit secrets, keystores, or personal Firebase credentials.

## Known Gaps

- The Flutter app still needs broader widget and integration coverage across the main transfer flows.
- The app still needs broader release-build device QA across Android, Windows and macOS; iOS has none.
- The Windows installer is unsigned until code-signing secrets are configured.
- Nearby transport is secured at the application layer, but the overall threat model should still be reviewed before sensitive or large-scale deployment.

## License

This project is licensed under the MIT License. See `LICENSE`.
