# Production Known Device Logs

These Android log lines are currently classified as non-blocking device,
vendor, or Play-services noise. Treat them as app-owned bugs only when they are
paired with a Flutter exception, ANR, crash, failed user action, or repeatable
functional regression.

## Google Play services broker warnings

Sample:

```text
E/GoogleApiManager: Failed to get service from broker.
java.lang.SecurityException: Unknown calling package name 'com.google.android.gms'.
ConnectionResult{statusCode=DEVELOPER_ERROR}
```

Classification: non-blocking unless Firebase Auth, Messaging, App Check, or a
user-visible Google service flow fails. This is commonly emitted by Play
services internals on some devices.

## ProviderInstaller and Phenotype warnings

Sample:

```text
W/ProviderInstaller: Failed to load providerinstaller module
W/FlagRegistrar: API: Phenotype.API is not available on this device.
```

Classification: non-blocking when the app continues network operations
normally. Track only if TLS/network requests fail on the same device.

## MIUI, gralloc, and graphics allocator warnings

Sample:

```text
E/gralloc4: Unrecognized and/or unsupported format
E/AHardwareBuffer: GraphicBuffer failed
W/libc: Access denied finding property "ro.vendor..."
```

Classification: vendor graphics/runtime noise unless there is a visible render
failure, black screen, crash, or Flutter rendering exception.

## Remote Config ABT without Analytics

Sample:

```text
W/FirebaseRemoteConfig: Could not update ABT experiments.
AbtException: The Analytics SDK is not available.
```

Classification: expected for this release. The app intentionally does not bundle
Firebase Analytics, so Remote Config A/B experiments are unsupported. Plain app
update Remote Config parameters are still loaded.
