# macOS builds, DMG distribution and updates

Zap has a native macOS runner, targeting macOS 12 or later. Release packaging
requires both Apple Silicon and Intel slices and produces a universal DMG and
ZIP. Build on a Mac with Xcode, Flutter 3.47.5 and CocoaPods; most plugins use
Swift Package Manager, with CocoaPods fallback for `local_notifier`.

## Free distribution

Building, ad-hoc signing, creating a DMG, and distributing through GitHub do
not require a paid Apple account. The default workflow uses this free route.
The downloaded app is **not Apple notarized**. Gatekeeper can block its first
launch until the user explicitly approves it in System Settings → Privacy &
Security. Do not instruct users to disable Gatekeeper globally.

Drag `Zap.app` from the DMG into a writable Applications folder before opening
it. `~/Applications` is an alternative when `/Applications` requires admin
access. Updates refuse to replace an app running from a read-only disk image
or a directory the user cannot write; Settings explains how to move it.

## Credential storage in free builds

Stock Firebase Auth on macOS uses the Data Protection Keychain. It requires a
provisioned signature with Keychain Sharing; compiling an ad-hoc app without
that entitlement produces `SecItemAdd (-34018)` and prevents login. The first
experimental Mac build exposed this limitation. Window/startup checks alone
cannot validate authentication.

`python3 scripts/build_macos.py` applies a small **macOS-only compatibility
patch** to the resolved Firebase Auth 12.19.0 and GoogleUtilities 8.1.x SDK
sources. It selects the encrypted login Keychain, preserving macOS Keychain
access controls and system permission prompts. App-owned secrets use the same
backend through the documented `MacOsOptions(usesDataProtectionKeychain: false)`.
Credentials are never moved into preferences or plain files. iOS/Catalyst keep
the original SDK behavior.

This is a maintained SDK adaptation, not Firebase's stock supported signing
configuration. Exact source hashes and replacement counts are checked before
each build; unknown SDK revisions fail until reviewed. Swift packages are
resolved into a dedicated cache, patched before compilation, and built with
automatic package resolution disabled. Raw Flutter builds do not apply the
patch and may fail authentication. Never package them as working free builds.

The built app must pass native checks for the file-picker read/write entitlement
and disposable Keychain write/read/delete operations before packaging.
Actual account sign-in, session restoration after relaunch, and access after
an older-to-newer update still require validation. macOS may ask the user to
approve access to Zap's own login-Keychain entries after an ad-hoc update;
do not broaden ACLs or disable system security to suppress those prompts.

Developer ID signing and notarization provide the standard public download
experience and require Apple Developer Program membership. These are optional
for this direct-distribution build, and do not unlock the transfer engine.
For an existing Developer ID certificate and `notarytool` keychain profile:

```sh
python3 scripts/package_macos_release.py \
  --signing-identity 'Developer ID Application: Your Name (TEAMID)' \
  --notary-profile zap-notary
```

Do not commit certificates, passwords, API keys or keychain profiles. The
workflow defaults to ad-hoc signing; the optional signing command above is a
local packaging path.

## Platform behavior

- The non-sandboxed direct-distribution runner supports user-selected files,
  incoming files, local-network discovery and outbound/inbound connections.
  It declares Bonjour `_zap._tcp`, local-network, camera and microphone usage.
- Firebase initialization uses the existing registered Apple application with
  bundle ID `com.sheersh.zap`, shared with iOS. Selection lives outside the
  generated Firebase options. There is no new Firebase project.
- Firebase Messaging/APNs registration is skipped on macOS. Transfer/update
  notifications are local while Zap is running. A completely quit app cannot
  receive push notifications or incoming transfers. Closing the window keeps
  Zap running; reopening its Dock icon restores the window.
- A per-user process lock prevents two app instances from opening the same
  database; a second launch activates the existing app.
- Active transfers prevent idle system sleep. Quit asks before interrupting a
  transfer and flushes recovery/history/storage. An update waits for the same
  transfer reservation used by Windows.
- This runner is for direct GitHub distribution; it is not a Mac App Store
  sandbox configuration. No keychain-sharing entitlement or development team
  is required for the free build.

## Native crypto (Rust)

`scripts/build_macos.py` first runs `scripts/macos_zap_crypto.py`, which builds
`native/zap_crypto` for `aarch64-apple-darwin` and `x86_64-apple-darwin`,
combines them with `lipo`, sets the install name to `@rpath/libzap_crypto.dylib`,
and checks both slices export the `zap_*` symbols. After `xcodebuild` the dylib
is copied into `Zap.app/Contents/Frameworks` and ad-hoc signed, then the app seal
is refreshed, so the DMG/ZIP packaging, `codesign --verify --deep` and the
updater (which replaces the whole bundle) need no special handling. Dart loads it
from `Contents/Frameworks` next to the executable (`ZapCryptoLibrary._open`).

Without `cargo` the build warns and continues; transfers then use the slower
pure-Dart AES-GCM/SHA-256. With `ZAP_REQUIRE_NATIVE_CRYPTO=1` (set by the
release job) a missing toolchain fails the build. Install the targets with
`rustup target add aarch64-apple-darwin x86_64-apple-darwin`. A raw
`flutter build macos` does not embed the library. The `macOS app bundles Rust
crypto` job in `pr_checks.yml` builds the app, verifies the embedded universal
dylib and runs the native cipher tests against it.

## Build and release

```sh
flutter pub get
python3 scripts/build_macos.py \
  --dart-define=MACOS_UPDATE_PUBLIC_KEY="$(cat windows/packaging/update-public-key.txt)" \
  --dart-define=MACOS_UPDATE_FEED=https://github.com/ChromaBeast/Zap-releases/releases/latest/download/macos-update.json
python3 scripts/package_macos_release.py
```

Outputs are `artifacts/Zap-macos-universal.dmg` for initial installation and
`artifacts/Zap-macos-universal.zip` for the updater. A plain developer build
without the pinned public key cannot check/install updates.

For live debugging with the same Keychain compatibility, build with
`python3 scripts/build_macos.py --debug`, launch
`build/macos/Build/Products/Debug/Zap.app`, then run `flutter attach -d macos`.
Do not use a stock `flutter run` rebuild for free-build authentication testing.

`.github/workflows/deploy_windows.yml` now builds **both desktop platforms**.
Its existing name/path and repository secret names are retained for continuity.
It uses the existing `WINDOWS_UPDATE_SIGNING_KEY` to sign the separate Mac feed;
The steps that create, upload to and publish the release each mint a one-hour
token from the Zap release GitHub App (`RELEASE_APP_CLIENT_ID` and
`RELEASE_APP_PRIVATE_KEY`; see `docs/windows_release_checklist.md`). No GitHub
token or private signing key is included in either application.

When publishing, `prepare_release` first creates (or, on a re-run, reuses) a
draft release in the public release repository. Each build then uploads its
assets straight onto that draft with `scripts/github_release_assets.py`, so no
workflow artifacts are stored (they count against the account's shared Actions
storage quota, which blocked v1.0.74–v1.0.80). The publish job waits for
validation plus both builds, checks the draft has all five assets (EXE, Windows
feed, DMG, ZIP, Mac feed), then publishes it as latest. An already-published
tag is never overwritten. A tag must match the stable `pubspec.yaml` version; issue a higher
version for each release. See [the shared release setup](windows_release_checklist.md).
Manual workflow dispatch defaults to `publish=false` for artifact validation.

Settings offers manual checks, notify at startup (default), or automatic
installation at startup. Non-manual modes also check every six hours while
running. Mac feeds use `macos-universal`; Windows feeds cannot install on Mac.
The app validates the Ed25519 feed signature, version, URL, size and SHA-256,
then rechecks the downloaded archive before native handoff. The native runner
checks archive paths, bundle identity, newer bundle version and code signature.
A copied helper waits for Zap to exit, stages beside the existing app, replaces
it, and reopens it. A failed replacement/relaunch restores the previous bundle.
User data lives outside the bundle and is retained.

## Validation and remaining device QA

Run Dart updater/platform tests, `python3 -m unittest discover -s test/scripts
-p '*_test.py'`, the full Flutter suite, analyzer and file-length/coverage gates.
SDK adapter tests reject changed/partial upstream patches. Native helper
tests exercise successful replacement, corrupt-code rejection
and rollback after launch failure using disposable signed fixture apps.
Packaging verifies the universal executable and deep code signatures.

Before broad public release, test sign-in/sign-out and persistence across
relaunch, friend/session actions, discovery and file selection, Mac ↔ Android
and Windows transfers on LAN/hotspot and remote/TURN networks, interrupted
transfers and recovery, notifications with a closed window, quit during a
transfer, and an actual older-to-newer update on clean Intel and Apple Silicon
machines. Unit/build/smoke checks do not replace this two-device validation.

References: [Flutter macOS support](https://docs.flutter.dev/platform-integration/macos/building),
[Apple notarization](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution),
[Developer ID certificates](https://developer.apple.com/help/account/certificates/create-developer-id-certificates/).
