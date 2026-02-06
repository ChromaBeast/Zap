---
description: Configure Firebase App Distribution (One-time setup)
---

# Configure Firebase App Distribution

This workflow helps you set up the "testers" group and add testers to your Firebase project. Run this ONCE before using the `distribute-apk` workflow.

## Prerequisites

1. Firebase CLI installed and authenticated (`firebase login`)
2. App registered in Firebase Console
3. **App ID:** `1:648089645835:android:960bf9c75131957105e80e`

## Steps

### 1. Create "testers" Group

// turbo
```bash
firebase appdistribution:group:create "testers" --app 1:648089645835:android:960bf9c75131957105e80e
```

### 2. Add Testers

Replace the emails below with your actual testers:

```bash
firebase appdistribution:testers:add user@example.com --group-alias "testers" --app 1:648089645835:android:960bf9c75131957105e80e
```

### 3. Verify Group

// turbo
```bash
firebase appdistribution:group:show "testers" --app 1:648089645835:android:960bf9c75131957105e80e
```
