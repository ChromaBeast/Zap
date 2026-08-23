# Windows Release Checklist

Companion to `docs/ux_and_cross_platform_findings.md` Part 2 (anchors below
point there unless noted). Pipeline: `.github/workflows/deploy_windows.yml`.

## Prerequisites (local build)

- Flutter 3.44.7 stable (same pin as CI).
- Visual Studio 2022 with the **Desktop development with C++** workload
  (MSVC, CMake, Windows 10/11 SDK). `flutter doctor -v` must show a Visual
  Studio install or `flutter build windows` fails at configure.
- Git; no Android/iOS toolchain needed.

## Triggering the pipeline

- Tag push matching `v*` (same pattern as Android/iOS deploys), or Actions ▸
  **Deploy Windows Artifact** ▸ Run workflow.
- Order: validate job (file lengths, `flutter analyze lib`, `flutter test`)
  → build job → zip of `build/windows/x64/runner/Release` → artifact
  `Zap-windows-x64` on the run page.
- Local equivalent: `flutter pub get && flutter analyze lib && flutter test &&
  flutter build windows --release`.

## Unsigned-artifact reality (current state)

- The exe is **not signed** — no keystore/cert secrets exist yet.
- SmartScreen shows "Windows protected your PC" on first run; testers click
  **More info → Run anyway** and confirm once. Expect the same nag per machine
  until reputation accrues with install volume over time.
- Signing is wired as commented-out hooks in the workflow (signtool with
  `WINDOWS_PFX_BASE64` / `WINDOWS_PFX_PASSWORD`, MSIX alternative). Enabling
  them requires adding those secrets — do not fabricate them in active steps.
- EV cert guidance: an EV code-signing certificate earns immediate SmartScreen
  reputation (no accumulation period), while OV certs start from zero like an
  unsigned binary. Azure Trusted Signing is the lower-overhead modern route if
  cert procurement is the blocker.

## Manual QA gate (known gaps — verify each before shipping a release)

- [ ] Cloud Functions callables on Windows: all `httpsCallable` calls are
      suspect (`cloud_functions` absent from Windows registrant) — exercise
      TURN cred fetch, transfer request/session, friend request, email
      discovery, account delete/export; record which fail.
- [ ] TURN relay: callable failure falls back to direct P2P silently
      (`turn_credentials_service.dart:138-143`) — verify remote transfer
      between symmetric-NAT networks degrades gracefully and note the failure
      mode users will hit.
- [ ] Push: FCM tokens are skipped on desktop — confirm local_notifier toasts
      arrive only while the app is running.
- [ ] QR scan is mobile-only — verify manual code entry path end-to-end.
- [ ] Video preview tile shows "Failed to play video" — expected; confirm it
      doesn't crash the details screen.
- [ ] RTDB offline persistence is disabled on desktop — check cold-start auth
      and first-transfer behavior with flaky network.
- [ ] Shorebird restart falls back to quitting the window — verify update UX
      is acceptable or hide the affordance pre-release.
- [ ] App-update gate / background service / share-target are absent on
      desktop — confirm no dead UI surfaces for them.
- [ ] Free-space preflight spawns PowerShell per check — works, but verify it
      isn't flagged/slowed under Defender policy.
- [ ] Desktop shell is stock runner — verify single-instance behavior (none),
      window state not persisted across launches, no tray icon; decide if any
      block the release.
- [ ] Window resize: set minimum sensible size, drag to smallest — layout
      must stay usable (nav rail, action buttons).
- [ ] Nav rail at wide sizes — stretch a maximized window on ≥2560px display;
      check rail alignment and content max-width.
- [ ] Network resilience: UDP 41541 + mDNS + HTTP/TCP across Defender profiles
      (Public/Private), multi-NIC host, hotspot with AP isolation; observe
      reusePort fallback (`offline_nearby_discovery_socket.dart:55-73`);
      confirm `windowsInfo.deviceId` survives rename/reinstall.
- [ ] Telemetry: Crashlytics/App Check off on desktop — confirm team accepts
      silent-failure risk for this channel.
