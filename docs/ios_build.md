# iOS runner

Android and Windows remain the primary targets. The iOS runner targets iOS 15
and later; building it does not establish real-device transfer or push support.

## Local builds

Use macOS with Xcode, its iOS SDK, CocoaPods, and the repository's Flutter
version (CI uses 3.47.5). From the repository root:

```bash
flutter pub get
flutter build ios --simulator --debug --flavor runner
flutter build ios --release --no-codesign --flavor runner
```

In VS Code, select **Zap (iOS)** from Run and Debug, then press F5 with an
iPhone simulator or device available. This configuration explicitly selects
the Runner scheme with `--flavor runner`, because dependencies can expose
additional schemes such as WebRTC. For a terminal launch:

```bash
flutter run --flavor runner -d <ios-device-id>
```

Flutter resolves Swift Package Manager plugins and installs CocoaPods for plugins
that still require them. The explicit `share_handler_ios_models` pod is required
by `share_handler_ios`. Open `ios/Runner.xcworkspace` when building in Xcode.
Do not edit generated registrants or files under `ios/Flutter/ephemeral`.

Debug, Profile, and Release each include their matching CocoaPods configuration
and Flutter's generated settings. Keep the iOS deployment target synchronized
in `ios/Podfile` and `ios/Runner.xcodeproj/project.pbxproj`. Current Flutter
removes `MinimumOSVersion` from `AppFrameworkInfo.plist` and sets it when
building the framework; do not reintroduce a hardcoded value there.

## Registration and permissions

The runner uses Flutter's [scene lifecycle](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate).
Register plugins and the `zap/storage` and `zap/foreground_service` channels in
`didInitializeImplicitFlutterEngine`, where the messenger is available.
Background notification actions use a separate plugin registrant callback;
keep it configured when changing the app delegate.

LAN discovery uses `_zap._tcp`, declared in `NSBonjourServices`. Camera and
location usage descriptions match the permissions requested by Dart. Swift
Package Manager's permission_handler integration reads the plist; the Podfile
enables the corresponding permissions for its CocoaPods fallback.

## Device and release setup

- Configure the Firebase iOS application for `com.sheersh.zap` with FlutterFire
  and provide its local Firebase configuration before testing authentication
  and remote transfers. Do not commit credentials.
- Select a signing team and provisioning profile for device builds. An unsigned
  build verifies compilation and linking only.
- Configure Push Notifications, APNs credentials in Firebase, and the appropriate
  background notification capability before testing FCM. A simulator build does
  not verify APNs token registration.
- Incoming shares from other apps need a separately configured share extension
  and app group; the runner alone does not provide that extension.
- Test QR scanning, local-network permission prompts, LAN discovery, secure
  pairing, and transfer interruption on physical devices. iOS uses the LAN path;
  Android's Nearby Connections transport stays Android-only.

The custom transfer background-task channel grants only the time permitted by
iOS. Verify expiration handling on devices before relying on background transfers.
