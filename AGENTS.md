# Zap — shared coding-agent guide

This is the source of truth for every coding harness. Read it once per task;
if already in context, do not read it again. Harness entry files reference
this guide rather than copy it.
Flutter P2P file sharing: Firebase-signaled WebRTC, friend request/session
sharing, and offline LAN/hotspot sharing. Primary targets: Android (Play
tracks) and Windows; macOS ships via GitHub releases. Web supports sign-in,
friends and file sharing; native nearby discovery and background transfers
remain platform-specific (`docs/web_build.md`). The iOS runner compiles but has
no device QA or release (`docs/ios_build.md`).
Stack: Riverpod, custom Zap locator, GoRouter, Drift/GetStorage,
flutter_webrtc, nsd, Firebase, Rust `native/zap_crypto`, Shorebird.

## Start with the task

1. Use the user's paths/symbols first. Otherwise read only the matching section
   of `docs/agent-task-map.md`; search its headings before opening a section.
2. Check `git status --short`. Preserve unrelated work already present.
3. Read the entry file and relevant tests. Follow imports, callers and
   same-prefix sibling files only when needed to understand the change.
4. Search the relevant subtree with a file/type filter before widening scope.
   Search `LIB_MINDMAP.md` for missing entries; never read the index in full.
5. Widen only for a concrete dependency, failing check or unanswered question.
   Do not inventory the repository or read every architecture document first.
6. Edit surgically, run focused checks, and report results and limitations.
   Update the task map when an entry moves or becomes misleading.

For routine fixes, aim to start with 2–4 source/test files. This is a starting
budget, not a cap: inspect enough context for correctness, especially crypto,
concurrency and transfer lifecycle work. Documentation-only tasks need no Dart
source exploration or Flutter tests.

## Where to look

- `lib/features/transfers/`: file_selection, friend_share, history, local_share,
  qr_share, remote_share; shared services/widgets support these workflows.
- `lib/features/`: app_shell, auth, friends, onboarding, profile.
- `lib/app/`: bootstrap, routes, providers, middleware, theme, background.
- `lib/core/`: design system/navigation/widgets; `lib/shared/`: database,
  models, repositories, services, state, utilities and shared widgets.
- `test/`: feature/shared tests; `functions/social_nudge/`: cloud functions.
- Regenerate the file index as needed: `python scripts/generate_lib_mindmap.py`.

## Constraints

- Size for readability, not a number (`scripts/check_dart_code_size.dart`):
  functions, methods and `build` stay at or below 80 lines; files stay at or
  below 600, and a file over 400 holds one public component plus private
  helpers; `part` files are at least 40 lines. Split by responsibility, never
  just to fit a limit, and keep a small helper next to its only caller rather
  than in its own file. Over-limit members in `scripts/code_size_baseline.json`
  predate the rule: shrink them when you touch them, never add entries.
- Never hand-edit generated Dart (`*.g.dart`, `*.freezed.dart`, `*.mocks.dart`).
- Never commit secrets, keystores or Firebase credentials.
- Before changing nearby pairing, identity, authentication or encryption, read
  `docs/security_audit_nearby_transport.md`. Preserve X25519 identity keys,
  AES-GCM payloads and verification-code pairing.
- For transfer architecture changes, read the relevant sections of
  `docs/transfer_architecture_analysis.md`; for restructuring, use
  `docs/maintainability_guardrails.md`. Do not load these for unrelated UI work.

## Checks

Use the narrowest relevant test while iterating:
`flutter test test/path/to/one_test.dart`.
For Dart changes, run `flutter analyze lib` (never bare `flutter analyze`) and
`dart run scripts/check_dart_code_size.dart`.
Before committing app changes, run the full suite once. CI order:
`check_dart_code_size.dart` → `check_zap_locator_usage.dart` →
`check_empty_catches.dart` → `flutter analyze lib` → Rust tests
(`cargo test --release --locked` in `native/zap_crypto`) → bundled tests (`dart run scripts/generate_test_bundle.dart`,
then `flutter test --coverage test/_bundle/*_bundle.dart`) →
`dart run scripts/check_coverage.dart`. CI uses Flutter 3.50.1.
The bundle runs every VM test file in a few shared isolates; a failure is
reported under the file's path as a group name, so re-run that file alone.
A test file that leaks global state: reset it in
`test/support/test_bundle_isolation.dart` or list the file in the script's
`_ownIsolate`. Never edit or commit the generated `test/_bundle/`.
Cloud function changes: run `npm test` in `functions/social_nudge` (rules tests:
`npm run test:rules`, needs Firebase emulators).
Use `flutter pub get` only when dependency/setup work requires it; regenerate
code with `dart run build_runner build --delete-conflicting-outputs` as needed.

## Keep context small

- Do not read/search `vendor/`, `build/`, `.dart_tool/`, `node_modules/`,
  `.firebase/`, `coverage/`, generated Dart, lockfiles, `*.log` or
  `analyze_*.txt`. Read `pubspec.yaml` for declared dependencies.
  These exclusions apply even when a harness has no ignore-file support.
- Bound file reads and search output. Search filenames before file contents.
  Do not repeat reads already in context unless the file changed.
- Never save command output to a dump and read it back. Filter inline, but
  preserve exit status and enough diagnostics to identify failures.
- Delegate only substantial, independently scoped investigations when the
  harness supports it. Small fixes and known paths need no subagent. Give a
  delegate the question and paths, request a short answer with locations, and
  avoid repeating its investigation. Delegation still consumes tokens.
- Load skills only for relevant work. Do not preload unrelated design/media
  guides. Choose model/effort according to complexity when the harness allows.
- For interrupted work, use a task-specific handoff based on
  `docs/agent-harness-setup.md` (Handoff template); read one only when resuming that task.
- If your harness does not discover this file, explicitly load `AGENTS.md`
  before code work. Setup: `docs/agent-harness-setup.md` (on demand).
