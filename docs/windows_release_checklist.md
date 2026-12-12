# Windows releases and updates

Windows x64 and universal macOS builds use `.github/workflows/deploy_windows.yml`
(workflow name "Deploy Desktop Artifacts"). The workflow
produces `Zap-windows-x64-Setup.exe`, `windows-update.json`, and the macOS
DMG/ZIP/feed described in [macOS builds](macos_build.md). They are
published as releases of this repository:
https://github.com/ChromaBeast/Zap/releases.

Status (2026-12-12): v1.0.91 (1.0.91+102) is published as the latest release
with signed update feeds. The Windows installer is **unsigned** (no Authenticode
certificate), so SmartScreen shows an unknown-publisher warning. Owner open
item: obtain a code-signing certificate and add the two secrets below.

## User behavior

Settings → App updates offers three persisted choices:

- **Manual checks only:** no startup or scheduled update requests. Use
  **Check for updates**, then **Install and restart**.
- **Notify me at startup**: check on launch and every six hours while
  running. Show a Windows notification once per new version. The user installs
  from Settings.
- **Install automatically at startup** (default): check on launch and every six hours
  while running, download and verify the installer, then install and reopen.

Both manual and automatic installation wait for active transfers to finish.
A pending installation can be cancelled. Changing an automatic preference to
manual/notify cancels an automatic handoff that has not started. Settings show
progress, release notes, current version, availability and retryable failures.
Zap checks while running (including its tray); a completely closed app does
not check. No Firebase account, FCM token or Shorebird release is required for
this Windows full-application updater.

## Trust and installation

The feed contains an exact base64 payload plus its Ed25519 signature. The app
pins the public key at build time, rejects prereleases/platform mismatches,
compares semantic versions and build numbers, and verifies the installer size
and SHA-256 before handing off. HTTPS redirects stay HTTPS. Download and feed
sizes and network waits are bounded. No GitHub access token ships in the app.
The installer is checked again immediately before launching.

Inno Setup installs per user under `%LOCALAPPDATA%\Programs\Zap`, normally
without administrator access. The entire Flutter Release directory and Visual
C++ runtime DLLs are bundled. During updates the installer waits for the
original Zap PID to exit, rechecks the single-instance mutex before replacing
files, and reopens Zap. Setup adds a private-profile inbound firewall rule
(`netsh`) only when it runs elevated; the default `PrivilegesRequired=lowest`
install skips it (see `windows/packaging/zap.iss`). An installer failure is recorded in `install.log`
inside the temporary `zap-update-*` directory; reopening the existing app lets
the user retry. User data is outside the installation folder and is retained.

Ed25519 signatures authenticate updates independently of Windows Authenticode.
Without an Authenticode certificate, Windows can show an unknown-publisher or
SmartScreen warning. The `WINDOWS_PFX_BASE64` and `WINDOWS_PFX_PASSWORD` Actions
secrets are not set, so the installer is unsigned; do not claim otherwise.
Add both secrets to enable signing in the workflow (signtool step). Signing does
not guarantee SmartScreen reputation.

## One-time repository setup

- Actions secret `WINDOWS_UPDATE_SIGNING_KEY`: PEM Ed25519 private key.
- Committed public key: `windows/packaging/update-public-key.txt`.
- Release publishing uses the workflow's own `GITHUB_TOKEN` (`contents:
  write` on the release jobs only); no personal token or GitHub App is needed.
- Optionally protect the `windows-release` GitHub environment for release review.

The first key was configured during setup. Its local private backup is outside
this repository at `~/.config/zap-release/update-signing-key.pem`. Back it up
securely. Never commit it. Losing/changing the key prevents existing builds
from trusting future updates; plan a migration signed by the existing key.
Do not run keygen again for routine releases.

For a fresh project only:

```sh
python3 scripts/windows_release.py keygen \
  --private-key ~/.config/zap-release/update-signing-key.pem \
  --public-key-file windows/packaging/update-public-key.txt
```

## Building and publishing

CI uses Flutter 3.50.1 (`FLUTTER_VERSION` in the workflow, same as `pr_checks.yml`). Local Windows builds need Visual Studio 2022 with
Desktop development with C++, the Windows SDK, Inno Setup 6, and OpenSSL 3.
Run the workflow manually with **publish=false** to validate an installer
without publishing. It runs code size → analyze → locator and empty-catch checks →
bundled tests/coverage → script tests, then builds, packages, signs the feed, then smoke-tests install,
update wait/relaunch, and uninstall on Windows. Such unpublished runs keep
their installers as workflow artifacts for one day; publishing runs store none.
The Windows job has an "Ensure unzip is available" step because the
`windows-latest` image no longer ships `unzip`, which the Flutter setup action
needs (added after the v1.0.91 tag run failed with exit 127).

For a release, increase `version:` in `pubspec.yaml`, including its numeric
build number (for example `1.0.91+102`), commit the release changes, and push the
matching tag (`v1.0.91`). The tag publishes the desktop builds and also triggers
the Android workflow; the manual workflow with **publish=true** does the same
for an existing version. Publishing creates a draft first, each build uploads
its installer and feed straight onto it, and only once both platforms' assets
are attached is it published as latest, preventing a feed pointing to a missing
installer. A failed run can be re-run: the draft is reused and re-uploaded
assets replace the earlier ones. Existing
published tags are not overwritten; issue a higher version for a correction.

The latest feed URL stays fixed:
`https://github.com/ChromaBeast/Zap/releases/latest/download/windows-update.json`.
Builds before the move to this repository read the same path under
`ChromaBeast/Zap-releases`; see "Migrating from Zap-releases" below.
GitHub's automatic source ZIP is not the installer. Distribute the Setup.exe.
Release versions must increase, and stable tags must match the version in the
app. The updater rejects prereleases. New version availability is polled, not
an instantaneous server push.

A raw `flutter build windows --release` is a developer build with updater
configuration absent. To test updates locally, supply these Dart defines:
`WINDOWS_UPDATE_FEED` (HTTPS feed URL) and `WINDOWS_UPDATE_PUBLIC_KEY` (the base64
contents of the public-key file). The workflow supplies both automatically.

## Migrating from Zap-releases

Desktop builds up to v1.0.84 poll the feed in `ChromaBeast/Zap-releases`.
The app does not pin the download host: the signed feed names the installer
URL. To move those users over, once, after the first release published in this
repository:

1. Download `windows-update.json` and `macos-update.json` from that release.
2. In `ChromaBeast/Zap-releases`, publish a release (same tag) with only those
   two files attached, marked latest. They point at installers in this
   repository and keep the original Ed25519 signatures.
3. Installed apps update to the new build, which reads this repository's feed.
   Leave that final Zap-releases release in place (archive the repository
   rather than deleting it) so late upgraders still find it.

## Release validation on physical Windows machines

CI smoke tests cannot prove hardware/network behavior. Before broad release:

- [ ] Run on a clean supported Windows x64 PC without Visual Studio/Flutter.
- [ ] Exercise sign-in, friend requests, session creation, and account operations.
- [ ] Transfer Windows ↔ Android on LAN/hotspot and across different networks;
      force a TURN relay and confirm credentials use the desktop REST fallback.
- [ ] Test firewall prompts on Private/Public profiles and multi-NIC machines.
- [ ] Install version N; publish N+1; verify notification/manual/automatic modes,
      transfer deferral/cancel, preferences retained, and automatic relaunch.
- [ ] Test interrupted downloads, unavailable feed, corrupted installer,
      restart/retry, and running an older installer while Zap is open.
- [ ] Verify window resize, notifications, QR manual-entry fallback, file saving,
      and storage/free-space checks.

Firebase's official Flutter documentation still describes Windows support as
intended for local development rather than production. This repository has
Windows plugin implementations registered for core/auth/database/Remote Config,
and a callable HTTP fallback; those do not change Firebase's support policy.
Treat it as an explicit product dependency limitation, not a claim that the app
has production support from Firebase.

## macOS and DMG

The native Mac runner and verified ZIP updater are implemented. The shared
workflow builds a free ad-hoc signed universal DMG alongside Windows and
publishes both sets of assets together. See [macOS builds and device
validation](macos_build.md) for setup, first-launch approval, permissions,
notification behavior, and optional Developer ID signing/notarization.

References:
- https://firebase.google.com/docs/flutter/setup
- https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases
- https://developer.apple.com/help/account/certificates/create-developer-id-certificates/
- https://developer.apple.com/help/account/membership/program-enrollment/
