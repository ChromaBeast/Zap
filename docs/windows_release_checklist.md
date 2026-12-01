# Windows releases and updates

Windows x64 and universal macOS builds use `.github/workflows/deploy_windows.yml`. The workflow
produces `Zap-windows-x64-Setup.exe`, `windows-update.json`, and the macOS
DMG/ZIP/feed described in [macOS builds](macos_build.md). Application
source stays private; public binaries live in
https://github.com/ChromaBeast/Zap-releases.

## User behavior

Settings → App updates offers three persisted choices:

- **Manual checks only:** no startup or scheduled update requests. Use
  **Check for updates**, then **Install and restart**.
- **Notify me at startup** (default): check on launch and every six hours while
  running. Show a Windows notification once per new version. The user installs
  from Settings.
- **Install automatically at startup:** check on launch and every six hours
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
files, and reopens Zap. An installer failure is recorded in `install.log`
inside the temporary `zap-update-*` directory; reopening the existing app lets
the user retry. User data is outside the installation folder and is retained.

Ed25519 signatures authenticate updates independently of Windows Authenticode.
Without an Authenticode certificate, Windows can show an unknown-publisher or
SmartScreen warning. This is still an unsigned Windows installer; do not claim
otherwise. Configure `WINDOWS_PFX_BASE64` / `WINDOWS_PFX_PASSWORD` to enable
installer Authenticode signing. Signing does not guarantee SmartScreen reputation.

## One-time repository setup

- Source Actions variable `WINDOWS_RELEASE_REPOSITORY`: `ChromaBeast/Zap-releases`.
- Source Actions secret `WINDOWS_UPDATE_SIGNING_KEY`: PEM Ed25519 private key.
- Committed public key: `windows/packaging/update-public-key.txt`.
- Release publishing uses a GitHub App, not a personal token, because the
  source repository's default `GITHUB_TOKEN` cannot publish to another
  repository. The App's key does not expire; each job mints a token that lasts
  one hour.
  1. Create a GitHub App on the `ChromaBeast` account (Settings → Developer
     settings → GitHub Apps → New): any name and homepage URL, **Webhook
     off**, Repository permissions **Contents: Read and write** only, and
     "Only on this account".
  2. Install it on **only** `ChromaBeast/Zap-releases`.
  3. Generate a private key. Save it as Actions secret
     `RELEASE_APP_PRIVATE_KEY` and the App's Client ID as Actions variable
     `RELEASE_APP_CLIENT_ID` on the source repository.
  4. Delete the old `WINDOWS_RELEASE_TOKEN` secret and revoke that token.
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

CI uses Flutter 3.47.5. Local Windows builds need Visual Studio 2022 with
Desktop development with C++, the Windows SDK, Inno Setup 6, and OpenSSL 3.
Run the workflow manually with **publish=false** to validate an installer
without publishing. It runs lengths → analyze → tests/coverage and signing
script tests, builds, packages, signs the feed, then smoke-tests install,
update wait/relaunch, and uninstall on Windows. Such unpublished runs keep
their installers as workflow artifacts for one day; publishing runs store none.

For a release, increase `version:` in `pubspec.yaml`, including its numeric
build number (for example `1.0.52+63`), commit the release changes, and push the
matching tag (`v1.0.52`). The tag publishes the desktop builds and also triggers
the Android workflow; the manual workflow with **publish=true** does the same
for an existing version. Publishing creates a draft first, each build uploads
its installer and feed straight onto it, and only once both platforms' assets
are attached is it published as latest, preventing a feed pointing to a missing
installer. A failed run can be re-run: the draft is reused and re-uploaded
assets replace the earlier ones. Existing
published tags are not overwritten; issue a higher version for a correction.

The latest feed URL stays fixed:
`https://github.com/ChromaBeast/Zap-releases/releases/latest/download/windows-update.json`.
GitHub's automatic source ZIP is not the installer. Distribute the Setup.exe.
Release versions must increase, and stable tags must match the version in the
app. The updater rejects prereleases. New version availability is polled, not
an instantaneous server push.

A raw `flutter build windows --release` is a developer build with updater
configuration absent. To test updates locally, supply these Dart defines:
`WINDOWS_UPDATE_FEED` (HTTPS feed URL) and `WINDOWS_UPDATE_PUBLIC_KEY` (the base64
contents of the public-key file). The workflow supplies both automatically.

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
