# Zap — Agent Guide

Flutter P2P file-sharing app. Three transfer paths: Firebase-signaled WebRTC
(remote), friend-based share with request/session controls, and offline nearby
over LAN/hotspot. Primary targets **Android + Windows**. Web support is dropped.
The iOS runner is being enabled (iOS 15+, Swift Package Manager with CocoaPods
fallback); see `docs/ios_build.md` for build and device-setup requirements.

Read this file instead of exploring. If something here is wrong, fix this file.

## Commands

```bash
flutter pub get
flutter analyze lib                              # scope to lib/ -- see note below
flutter test
flutter test test/path/to/one_test.dart          # prefer this over the full suite
dart run scripts/check_dart_file_lengths.dart    # 300-LOC guardrail
dart run scripts/check_coverage.dart             # coverage threshold (CI)
dart run build_runner build --delete-conflicting-outputs
cd functions/social_nudge; npm test              # Cloud Functions
```

CI (`.github/workflows/pr_checks.yml`) runs, in order: file lengths, `flutter
analyze lib`, `flutter test --coverage`, coverage threshold. Flutter 3.47.5.

Always `flutter analyze lib`, never bare `flutter analyze` — the bare form also
analyzes `scripts/`, which contains known-broken files and produces noise that
is not your problem.

## Layout

```
lib/
  app/          bootstrap, routes, providers, middleware, theme, background
  core/         design system: navigation, theme, widgets
  shared/       database (Drift), models, repositories, services, state, utils, widgets
  features/     transfers(342) profile(58) friends(34) app_shell(20) auth(13) onboarding(7)
  l10n/
```

`features/transfers/` is over half the codebase. Its subtree:

```
transfers/
  file_selection/ friend_share/ history/ local_share/ qr_share/ remote_share/
  shared/services/
    networking/webrtc/          connection/ models/ state/ transfer/
    networking/offline_nearby/  LAN/hotspot transport
    networking/discovery/       UDP presence + NSD
    notification/ share/ targets/ transfer/
```

The live QR code is `features/transfers/qr_share/`.

Stack: Riverpod (+ custom `Zap` locator), GoRouter, Drift + GetStorage,
`flutter_webrtc`, `nsd`, Firebase (Auth/RTDB/Firestore/Functions/Messaging/
Crashlytics), Shorebird.

Orientation aids, cheaper than grepping:
- `LIB_MINDMAP.md` — per-file inventory of `lib/`. Grep it; do not read all 59KB
  (regen: `python scripts/generate_lib_mindmap.py`)
- `docs/` — 12 design/architecture notes, incl. `transfer_architecture_analysis.md`,
  `security_audit_nearby_transport.md`, `maintainability_guardrails.md`
- `README.md` — setup and Firebase wiring

## Hard constraints

- **Handwritten Dart files stay at or under 300 LOC.** CI fails otherwise. Split
  by responsibility; the existing `webrtc_transfer_*` split is the pattern.
- Generated files (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`) are excluded
  from the analyzer and must never be hand-edited.
- Never commit secrets, keystores, or Firebase credentials.
- Android device registration and background transfers share the persisted
  `DeviceInstallationIdentity`; never use `androidInfo.id` (an OS build ID).
- Nearby transport security (X25519 identity keys, AES-GCM payloads,
  verification-code pairing) is load-bearing. Do not weaken it for convenience;
  see `docs/security_audit_nearby_transport.md` first.

## Token discipline

The dominant cost in this repo is reading files that cannot change the answer.

1. **Orient before searching.** Use the layout above, `LIB_MINDMAP.md`, and
   `docs/` first. Blind repo-wide grep is the most common waste here.
2. **Delegate multi-file exploration to a subagent.** It runs in a separate
   context window and returns only a summary, so the search cost never enters
   this conversation. Use `zap-explorer` (Claude Code) or a `research` subagent
   (Antigravity).
3. **Never redirect command output to a file and then read it.** That is how the
   repo accumulated 1.4MB of stale `analyze_*.txt` dumps. Filter inline instead:
   `flutter analyze lib 2>&1 | Select-String -Pattern "error|warning"`
4. **Edit surgically.** Rewriting a 300-line file to change three lines costs
   300 lines of output tokens at roughly 5x the input rate. Use targeted edits.
5. **Read with `offset`/`limit`** on large files, and never re-read a file that
   is already in context.
6. **Run the narrowest test.** `flutter test test/one_test.dart` over the full
   suite while iterating; full suite once before committing.
7. **Match model to task.** Cheap/fast tier for edits, renames, and mechanical
   fixes; strong tier only for architecture, WebRTC/crypto reasoning, and
   debugging. This is the largest single lever on cost.

## Never read these

Excluded via `.antigravityignore` and `.claude/settings.json`, but do not try to
route around it: `vendor/` (7,887 files, ~103MB of third-party skills), `build/`,
`.dart_tool/`, `node_modules/`, `.firebase/`, `coverage/`, generated Dart,
lockfiles (`pubspec.lock`, `package-lock.json`), and any `*.log` or
`analyze_*.txt`. For dependency versions use `flutter pub deps` or read
`pubspec.yaml`, not the lockfile.
