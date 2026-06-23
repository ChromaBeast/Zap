---
description: Build and Distribute Prod APK to Testers
---

# Build and Distribute Prod APK Workflow

When you want to distribute a production version of the app, follow these steps to build the Flutter app using the `prod` flavor and upload it to Firebase App Distribution.

## Step 1: Build the APK
Run the following command in the terminal to build the arm64-v8a release APK with the `prod` flavor:
```bash
flutter build apk --release --flavor prod --target-platform android-arm64
```

## Step 2: Verify the Build
Check that the APK was successfully generated at the expected location:
`build/app/outputs/flutter-apk/app-prod-release.apk`

## Step 3: Upload to Firebase App Distribution
Use the Firebase CLI to upload the production APK:
```bash
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-prod-release.apk --app 1:906800143103:android:cc53fcac28bb5f97e68aca --groups "testers" --release-notes "New Prod build distributed via Zap Agent"
```
