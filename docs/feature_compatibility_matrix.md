# UniShare Feature Compatibility Matrix

This document provides a comprehensive overview of feature compatibility across Android, iOS, and Windows platforms.

## Legend

- ✅ **Supported**: Feature is fully supported
- ⚠️ **Platform-Specific**: Feature requires special implementation or has limitations
- ❌ **Unsupported**: Feature is not available
- ❓ **Untested**: Feature has not been tested

## Feature Matrix

| Feature | Android | iOS | Windows | Notes |
|---------|---------|-----|---------|-------|
| Camera Permission | ✅ Supported | ✅ Supported | ❌ Unsupported | Android: Runtime camera permission for QR scanning; iOS: Runtime camera permission for QR scanning; Windows: Not applicable - no camera features |
| Database Migrations | ✅ Supported | ✅ Supported | ✅ Supported | Android: Database migrations execute consistently across all platforms; iOS: Database migrations execute consistently across all platforms; Windows: Database migrations execute consistently across all platforms |
| Device Info | ✅ Supported | ✅ Supported | ✅ Supported | Android: Device information available on all platforms; iOS: Device information available on all platforms; Windows: Device information available on all platforms |
| File Path Handling | ✅ Supported | ✅ Supported | ✅ Supported | Android: Handles content:// URIs and file:// paths; iOS: Handles app sandbox paths; Windows: Handles Windows paths including UNC paths |
| File Picker | ✅ Supported | ✅ Supported | ✅ Supported | Android: Scoped storage support for API 29+; iOS: Document picker with app sandbox support; Windows: Standard Windows file picker |
| Firebase App Check | ✅ Supported | ✅ Supported | ❌ Unsupported | Android: Play Integrity provider used for production; iOS: App Attest provider used for production; Windows: App Check not available on Windows |
| Firebase Auth | ✅ Supported | ✅ Supported | ✅ Supported | Android: Firebase Authentication is fully supported on all platforms; iOS: Firebase Authentication is fully supported on all platforms; Windows: Firebase Authentication is fully supported on all platforms |
| Firebase Firestore | ✅ Supported | ✅ Supported | ✅ Supported | Android: Firestore is fully supported on all platforms; iOS: Firestore is fully supported on all platforms; Windows: Firestore is fully supported on all platforms |
| Firebase Functions | ✅ Supported | ✅ Supported | ✅ Supported | Android: Cloud Functions can be called from all platforms; iOS: Cloud Functions can be called from all platforms; Windows: Cloud Functions can be called from all platforms |
| Firebase Messaging | ✅ Supported | ✅ Supported | ❌ Unsupported | Android: Full FCM support with background notifications; iOS: Full FCM support with APNs integration; Windows: FCM not supported - in-app status updates used as fallback |
| Firebase Realtime Database | ✅ Supported | ✅ Supported | ⚠️ Platform-Specific | Android: Full support with offline persistence enabled; iOS: Full support with offline persistence enabled; Windows: Supported but persistence is disabled (not available on Windows) |
| Local Database (Drift) | ✅ Supported | ✅ Supported | ✅ Supported | Android: SQLite with sqlite3_flutter_libs for native support; iOS: SQLite with sqlite3_flutter_libs for native support; Windows: SQLite with appropriate Windows bindings |
| Local Notifications | ✅ Supported | ✅ Supported | ❌ Unsupported | Android: Full local notification support; iOS: Full local notification support; Windows: Not supported - in-app status updates used instead |
| Network Info | ✅ Supported | ✅ Supported | ✅ Supported | Android: Network information available on all platforms; iOS: Network information available on all platforms; Windows: Network information available on all platforms |
| Notification Permission | ⚠️ Platform-Specific | ✅ Supported | ❌ Unsupported | Android: POST_NOTIFICATIONS required for API 33+ (Android 13+); iOS: Notification permission requested at runtime; Windows: Not applicable - no notification features |
| Push Notifications | ✅ Supported | ✅ Supported | ❌ Unsupported | Android: FCM push notifications with background handling; iOS: FCM push notifications via APNs; Windows: Not supported - in-app status updates used instead |
| QR Code Generation | ✅ Supported | ✅ Supported | ✅ Supported | Android: QR code generation works on all platforms; iOS: QR code generation works on all platforms; Windows: QR code generation works on all platforms |
| QR Code Scanning | ✅ Supported | ✅ Supported | ❌ Unsupported | Android: Full camera-based QR scanning with permission handling; iOS: Full camera-based QR scanning with permission handling; Windows: QR scanning unavailable - manual code entry provided as alternative |
| Share Handler | ✅ Supported | ✅ Supported | ⚠️ Platform-Specific | Android: Full share intent support for receiving files; iOS: Share extension support for receiving files; Windows: Limited support - standard file picker used as alternative |
| Storage Permission | ⚠️ Platform-Specific | ✅ Supported | ❌ Unsupported | Android: API 33+: READ_MEDIA_* permissions; API <33: READ_EXTERNAL_STORAGE; iOS: Handled through document picker - no explicit permission needed; Windows: Not applicable - standard file picker used |
| WebRTC File Transfer | ✅ Supported | ✅ Supported | ✅ Supported | Android: File transfers work between any combination of platforms; iOS: File transfers work between any combination of platforms; Windows: File transfers work between any combination of platforms |
| WebRTC P2P Connections | ✅ Supported | ✅ Supported | ✅ Supported | Android: WebRTC peer-to-peer connections work on all platforms; iOS: WebRTC peer-to-peer connections work on all platforms; Windows: May require Windows Firewall approval on first use |

## Summary

Total features analyzed: 22

### Platform Support Summary

- **Android**: 20/22 features fully supported
- **iOS**: 22/22 features fully supported
- **Windows**: 12/22 features fully supported
