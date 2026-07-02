---
description: Build Android App Bundle (AAB) in Prod Flavor
---

# Build Production AAB Workflow

This workflow builds the Android App Bundle (.aab) with the `prod` flavor for publishing to the Google Play Store.

## Step 1: Clean Build Cache
Before building the production release, it is recommended to clean previous build artifacts:
```bash
flutter clean
flutter pub get
```

## Step 2: Build the AAB
Run the following command to build the release App Bundle with the `prod` flavor:
```bash
flutter build appbundle --release --flavor prod
```

## Step 3: Verify the Build
Verify that the `.aab` file was successfully generated at the standard output path:
`build/app/outputs/bundle/prodRelease/app-prod-release.aab`
