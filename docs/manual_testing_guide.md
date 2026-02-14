# Manual Testing Guide for Android Release Build

## Overview

The Android release build has been successfully created. This guide provides instructions for manual testing on a physical Android device or emulator.

## Prerequisites

1. **Android Device or Emulator**
   - Android 9.0 (API 28) or higher
   - Recommended: Android 13 (API 33) or higher to test notification permissions
   - Camera (for QR code scanning)
   - Internet connection

2. **ADB (Android Debug Bridge)**
   - Ensure ADB is installed and device is connected
   - Enable USB debugging on your device

3. **Firebase Configuration**
   - Ensure Firebase project is properly configured
   - Test user accounts should be available

## Installation

### Option 1: Install APK via ADB

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Option 2: Transfer APK to Device

1. Copy `build/app/outputs/flutter-apk/app-release.apk` to your device
2. Open the APK file on your device
3. Allow installation from unknown sources if prompted
4. Install the app

## Testing Checklist

### 1. Firebase Authentication (Priority: HIGH)

**Test Cases:**
- [ ] Launch app and verify Firebase initialization
- [ ] Register a new user account
- [ ] Log in with existing credentials
- [ ] Log out
- [ ] Verify session persistence (close and reopen app)
- [ ] Test invalid credentials error handling
- [ ] Test network error handling

**Expected Results:**
- All authentication operations should work smoothly
- Errors should be displayed clearly to the user
- Session should persist across app restarts

### 2. Firebase Realtime Database (Priority: HIGH)

**Test Cases:**
- [ ] Create/write data to the database
- [ ] Read data from the database
- [ ] Verify real-time updates (use two devices if possible)
- [ ] Test offline mode (disable internet, make changes, re-enable)
- [ ] Verify data syncs after reconnection
- [ ] Test database persistence (close app, reopen, verify data is still there)

**Expected Results:**
- All CRUD operations should work
- Real-time updates should appear immediately
- Offline changes should sync when connection is restored
- Data should persist locally when offline

### 3. WebRTC File Transfers (Priority: HIGH)

**Test Cases:**
- [ ] Initiate a file transfer between two devices
- [ ] Select a file to transfer
- [ ] Monitor transfer progress
- [ ] Verify file is received correctly
- [ ] Test transfer cancellation
- [ ] Test network interruption during transfer
- [ ] Test reconnection after network change
- [ ] Test with various file sizes (small, medium, large)
- [ ] Test with different file types (images, videos, documents)

**Expected Results:**
- Peer connections should establish successfully
- File transfers should complete without corruption
- Progress should be accurately displayed
- Network changes should be handled gracefully
- Transfers should resume or fail gracefully on interruption

### 4. QR Code Functionality (Priority: HIGH)

**Test Cases:**
- [ ] Generate a QR code for connection
- [ ] Scan a QR code with camera
- [ ] Verify camera permission request appears
- [ ] Test permission denial handling
- [ ] Verify connection is established after QR scan
- [ ] Test QR code in low light conditions
- [ ] Test QR code at various distances

**Expected Results:**
- QR codes should generate correctly
- Camera should open for scanning
- Permission request should appear on first use
- Scanning should work reliably
- Connection should establish after successful scan

### 5. File Picker and Sharing (Priority: HIGH)

**Test Cases:**
- [ ] Open file picker
- [ ] Select a single file
- [ ] Select multiple files
- [ ] Test file type filtering
- [ ] Share a file TO the app from another app (e.g., Gallery, Files)
- [ ] Verify storage permission request (API level appropriate)
- [ ] Test permission denial handling
- [ ] Test with various file types

**Expected Results:**
- File picker should open correctly
- File selection should work smoothly
- Share intent should be handled correctly
- Permissions should be requested appropriately based on Android version
- Selected files should be accessible

### 6. Notifications (Priority: MEDIUM)

**Test Cases:**
- [ ] Trigger a local notification
- [ ] Verify notification appears in notification tray
- [ ] Tap notification and verify app opens
- [ ] Test notification permission request (Android 13+)
- [ ] Test permission denial handling
- [ ] Test push notifications (if Firebase Messaging is configured)
- [ ] Test notification actions (if implemented)

**Expected Results:**
- Notifications should appear correctly
- Permission request should appear on Android 13+
- Tapping notifications should open the app
- Push notifications should be received

### 7. Permission Requests (Priority: MEDIUM)

**Test Cases:**
- [ ] Camera permission request flow
- [ ] Storage permission request flow (verify correct permissions for Android version)
- [ ] Notification permission request flow (Android 13+)
- [ ] Test "Don't ask again" scenario
- [ ] Verify app redirects to settings when permission is permanently denied
- [ ] Test app behavior when permissions are denied

**Expected Results:**
- Permission dialogs should appear at appropriate times
- Permission rationale should be clear
- App should handle denials gracefully
- Settings redirect should work when needed

### 8. Local Database (Priority: MEDIUM)

**Test Cases:**
- [ ] Verify app launches successfully (database initializes)
- [ ] Create data in the app
- [ ] Close and reopen app
- [ ] Verify data persists
- [ ] Test CRUD operations
- [ ] Test with large amounts of data

**Expected Results:**
- Database should initialize without errors
- Data should persist across app restarts
- All database operations should work correctly
- No data corruption

### 9. Device and Network Info (Priority: LOW)

**Test Cases:**
- [ ] Verify device info is retrieved correctly
- [ ] Check network status detection
- [ ] Switch between WiFi and mobile data
- [ ] Verify network type is detected correctly
- [ ] Test airplane mode handling

**Expected Results:**
- Device information should be accurate
- Network status changes should be detected
- App should handle network changes gracefully

### 10. App Stability and Performance (Priority: HIGH)

**Test Cases:**
- [ ] Launch app multiple times
- [ ] Use app for extended period
- [ ] Switch between features rapidly
- [ ] Test with low memory conditions
- [ ] Test with poor network conditions
- [ ] Monitor for crashes or ANRs (App Not Responding)
- [ ] Check battery usage
- [ ] Monitor app size and memory usage

**Expected Results:**
- App should launch quickly
- No crashes or freezes
- Smooth transitions between screens
- Reasonable battery consumption
- Acceptable memory usage

## Testing on Different Android Versions

If possible, test on multiple Android versions:

- **Android 9-12 (API 28-32)**: Test legacy storage permissions
- **Android 13+ (API 33+)**: Test new media permissions and notification permissions
- **Android 14+ (API 34+)**: Test latest Android features and restrictions

## Reporting Issues

When reporting issues, include:

1. **Device Information**
   - Device model
   - Android version
   - Available storage
   - Network type

2. **Steps to Reproduce**
   - Detailed steps to reproduce the issue
   - Expected behavior
   - Actual behavior

3. **Logs**
   - Use `adb logcat` to capture logs
   - Filter for app-specific logs: `adb logcat | grep -i unishare`

4. **Screenshots/Videos**
   - Visual evidence of the issue
   - Screen recordings for complex issues

## Performance Profiling (Optional)

For advanced testing:

```bash
# Monitor app performance
adb shell dumpsys meminfo com.sheersh.unishare

# Monitor network usage
adb shell dumpsys netstats | grep com.sheersh.unishare

# Monitor battery usage
adb shell dumpsys batterystats com.sheersh.unishare
```

## Automated Testing Commands

```bash
# Check if app is installed
adb shell pm list packages | grep com.sheersh.unishare

# Launch app
adb shell am start -n com.sheersh.unishare/.MainActivity

# Clear app data (for fresh testing)
adb shell pm clear com.sheersh.unishare

# Uninstall app
adb uninstall com.sheersh.unishare

# Capture logs
adb logcat -c  # Clear logs
adb logcat > app_logs.txt  # Capture logs to file
```

## Test Results Documentation

After completing testing, update `docs/android_release_test_results.md` with:

- ✅ for passed tests
- ❌ for failed tests
- ⚠️ for tests with issues
- 🔄 for tests not yet performed

Include detailed notes for any issues found.

## Next Steps After Testing

1. **If all tests pass:**
   - Update test results document
   - Proceed with Play Store submission
   - Upload `build/app/outputs/bundle/release/app-release.aab`

2. **If issues are found:**
   - Document all issues in detail
   - Prioritize issues by severity
   - Fix critical issues before submission
   - Re-build and re-test

## Play Store Submission Checklist

Before submitting to Play Store:

- [ ] All critical features tested and working
- [ ] No crashes or critical bugs
- [ ] App complies with Play Store policies
- [ ] Privacy policy prepared (if required)
- [ ] Store listing prepared (title, description, screenshots)
- [ ] Content rating completed
- [ ] Target audience defined
- [ ] App signing configured in Play Console

---

**Note:** This is a comprehensive testing guide. Prioritize HIGH priority tests first, then proceed with MEDIUM and LOW priority tests as time permits.
