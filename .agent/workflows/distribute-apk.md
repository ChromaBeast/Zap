---
description: Build and Distribute Optimized APK to Testers
---

# Build and Distribute APK Workflow

When the user invokes the `/build-apk` command, follow these exact steps to build the Flutter app and upload it to Firebase App Distribution.

## Step 1: Build the APK
Run the following command in the terminal to build the arm64-v8a (often referred to as v8s) release APK:
```bash
flutter build apk --release --target-platform android-arm64
```

## Step 2: Verify the Build
Check that the APK was successfully generated at the expected location:
`build/app/outputs/flutter-apk/app-release.apk`

## Step 3: Upload to Firebase App Distribution
Use the Firebase CLI to upload the APK. (Ensure that the user is logged into Firebase CLI and has the correct project selected).
Run the following command:
```bash
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk --app 1:906800143103:android:cc53fcac28bb5f97e68aca --groups "testers" --release-notes "New build distributed via Zap Agent"
```

> [!NOTE]
> If you need to distribute for older devices (32-bit), use `app-armeabi-v7a-release.apk` instead.