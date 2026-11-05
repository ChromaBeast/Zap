# App Check rollout

Client: `lib/shared/services/firebase/firebase_app_check_setup.dart` activates
App Check on Android (Play Integrity) and iOS (App Attest, DeviceCheck
fallback). Debug builds use debug providers; register each debug token under
Firebase console > App Check > Apps > Manage debug tokens.
Windows, macOS and web are skipped (no production provider).

Server: `requireAppCheckWhenEnforced` in `functions/social_nudge/src/auth_guard.ts`
reads `APP_CHECK_MODE` (`off` default, `monitor`, `enforce`).

## Steps
1. Console: register Play Integrity (Android) and App Attest/DeviceCheck (iOS)
   for the app; add the Play signing SHA-256.
2. Ship the client release. Set `APP_CHECK_MODE=monitor` on the functions and
   watch the `app_check_missing` logs plus the App Check metrics dashboard.
3. Once mobile traffic is ~100% verified, decide on enforcement.

## Constraint: desktop clients
Firebase's console enforcement for RTDB/Firestore/Functions is per product, not
per platform. Windows is a primary target and cannot attest, so enabling
console enforcement, or `APP_CHECK_MODE=enforce`, would lock Windows out.
Do not enforce until Windows has an exemption (for example a separate
Firebase app without enforcement, or a custom App Check provider) agreed.
Auth, security rules and the callable rate limits remain the protection for
desktop in the meantime.
