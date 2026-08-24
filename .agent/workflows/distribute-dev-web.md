---
description: Build and Distribute Dev Web App to Firebase Hosting
---

# Build and Distribute Dev Web App Workflow

When you want to distribute the web version of Zap to Firebase Hosting, follow these steps to build the Flutter web app with the `dev` flavor and deploy it.

## Step 1: Build the Web App
Run the following command to build the release web bundle with the dev flavor:
```bash
flutter build web --release --dart-define=FLAVOR=dev
```

## Step 2: Deploy to Firebase Hosting
Deploy the built web bundle to Firebase Hosting:
```bash
firebase deploy --only hosting:app
```

## Step 3: Verify Deployment
Verify that the web app is hosted and accessible at:
`https://zap-by-sheersh.web.app` (or your configured Firebase Hosting domain)
