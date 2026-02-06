---
description: Build and Distribute Optimized APK to Testers
---

# Distribute Optimized APK

This workflow builds the optimized split APK (arm64-v8a) and distributes it to the "testers" group.
**Prerequisite:** Run `/config-distribute-apk` once to set up the testers group.

## Steps

### 1. Build Optimized Split APKs

// turbo
```bash
flutter build apk --split-per-abi --release
```

### 2. Distribute to Firebase

Uploads the **arm64-v8a** APK (compatible with most modern Android devices) to the "testers" group.

// turbo
```bash
firebase appdistribution:distribute build/app/outputs/flutter-apk/app-arm64-v8a-release.apk --app 1:648089645835:android:960bf9c75131957105e80e --groups "testers" --release-notes "New build distributed via UniShare Agent"
```

> [!NOTE]
> If you need to distribute for older devices (32-bit), use `app-armeabi-v7a-release.apk` instead.
