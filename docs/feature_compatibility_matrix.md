# UniShare Feature Compatibility Matrix

Generated: 2026-03-27T16:02:14.171381

## Legend

- Supported
- Platform-Specific
- Unsupported

## Feature Matrix

| Feature | Android | iOS | Windows | Notes |
| --- | --- | --- | --- | --- |
| Firebase Auth | Supported | Supported | Supported | Android: Firebase Authentication is fully supported.; iOS: Firebase Authentication is fully supported.; Windows: Firebase Authentication is fully supported. |
| Firebase Realtime Database | Supported | Supported | Platform-Specific | Android: Full support with offline persistence enabled.; iOS: Full support with offline persistence enabled.; Windows: Supported, but offline persistence is unavailable on Windows. |
| Firebase Firestore | Supported | Supported | Supported | Android: Firestore is fully supported.; iOS: Firestore is fully supported.; Windows: Firestore is fully supported. |
| Firebase Functions | Supported | Supported | Supported | Android: Cloud Functions calls are supported.; iOS: Cloud Functions calls are supported.; Windows: Cloud Functions calls are supported. |
| Firebase Messaging | Supported | Supported | Unsupported | Android: FCM works with background notifications.; iOS: FCM works through APNs integration.; Windows: FCM is unavailable; in-app status updates are the fallback. |
| Firebase App Check | Supported | Supported | Unsupported | Android: Play Integrity is used in production.; iOS: App Attest is used in production.; Windows: App Check is unavailable on Windows. |
| WebRTC P2P Connections | Supported | Supported | Supported | Android: Peer-to-peer connections work normally.; iOS: Peer-to-peer connections work normally.; Windows: May require a firewall approval on first use. |
| WebRTC File Transfer | Supported | Supported | Supported | Android: File transfer works across supported platforms.; iOS: File transfer works across supported platforms.; Windows: File transfer works across supported platforms. |
| QR Code Scanning | Supported | Supported | Unsupported | Android: Camera-based QR scanning is supported.; iOS: Camera-based QR scanning is supported.; Windows: Manual code entry is required on Windows. |
| QR Code Generation | Supported | Supported | Supported | Android: QR generation works normally.; iOS: QR generation works normally.; Windows: QR generation works normally. |
| File Picker | Supported | Supported | Supported | Android: Scoped storage is supported for modern Android APIs.; iOS: Document picker works inside the app sandbox.; Windows: The native Windows file picker is used. |
| Share Handler | Supported | Supported | Platform-Specific | Android: Android share intents are supported.; iOS: iOS share extension support is available.; Windows: Limited support; the standard file picker is the fallback. |
| File Path Handling | Supported | Supported | Supported | Android: Content and file URI paths are handled.; iOS: Sandbox paths are handled correctly.; Windows: Windows and UNC paths are handled correctly. |
| Local Notifications | Supported | Supported | Supported | Android: Local notifications are fully supported.; iOS: Local notifications are fully supported.; Windows: Local notifications work through local_notifier. |
| Push Notifications | Supported | Supported | Unsupported | Android: FCM push notifications support background handling.; iOS: Push notifications are delivered through APNs.; Windows: In-app status updates replace push notifications. |
| Camera Permission | Supported | Supported | Unsupported | Android: Runtime camera permission is handled for QR scans.; iOS: Runtime camera permission is handled for QR scans.; Windows: Camera permission is not required. |
| Storage Permission | Platform-Specific | Supported | Unsupported | Android: Android uses READ_MEDIA_* on API 33+ and legacy storage below that.; iOS: The document picker avoids explicit storage permission.; Windows: The standard file picker avoids storage permission. |
| Notification Permission | Platform-Specific | Supported | Unsupported | Android: POST_NOTIFICATIONS is required on Android 13 and newer.; iOS: Notification permission is requested at runtime.; Windows: Notification permission is not required. |
| Local Database (Drift) | Supported | Supported | Supported | Android: SQLite is available through native bindings.; iOS: SQLite is available through native bindings.; Windows: SQLite is available through Windows bindings. |
| Database Migrations | Supported | Supported | Supported | Android: Migrations run consistently across platforms.; iOS: Migrations run consistently across platforms.; Windows: Migrations run consistently across platforms. |
| Device Info | Supported | Supported | Supported | Android: Device information is available.; iOS: Device information is available.; Windows: Device information is available. |
| Network Info | Supported | Supported | Supported | Android: Network information is available.; iOS: Network information is available.; Windows: Network information is available. |

## Summary

Total features analyzed: 22

### Platform Support Summary

- Android: 20/22 fully supported
- iOS: 22/22 fully supported
- Windows: 13/22 fully supported
