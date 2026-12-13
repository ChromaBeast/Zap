# Running Zap against the Firebase Local Emulator Suite

Use this to record demo footage with made-up accounts without touching
production. A build only talks to the emulators when it is started with
`--dart-define=FIREBASE_EMULATOR_HOST=<host>`. Without the define (every
normal and release build) nothing changes.

With the define set, the app also:

- connects Auth (9099), Firestore (8080), Realtime Database (9000) and
  Functions (5001) to that host, right after each `Firebase.initializeApp`
  (main bootstrap, background transfer service, notification handlers);
- turns off Crashlytics, Analytics and Performance collection, whatever the
  stored consent is;
- skips App Check and RTDB persistence, and uses the in-app Remote Config
  defaults instead of fetching.

The Realtime Database namespace is `zap-by-sheersh-default-rtdb`, derived by
the SDK from the `databaseURL` in `lib/firebase_options.dart`.

## 1. Start the emulators

```sh
(cd functions/social_nudge && npm ci && npm run build)
mkdir -p emulator-data
firebase emulators:start --project zap-by-sheersh \
  --only auth,firestore,database,functions \
  --import emulator-data --export-on-exit emulator-data
```

`emulator-data/` is gitignored. The emulators listen on `0.0.0.0` so the
Android emulator can reach them. UI: <http://127.0.0.1:4000>.

Functions run locally with dummy secrets from `functions/social_nudge/.secret.local`.
Under the emulator (`FUNCTIONS_EMULATOR=true`) the push functions skip FCM and
connection timing skips PostHog, so nothing reaches a real Google or
third-party service. Production behaviour is unchanged.

## 2. Seed the demo accounts

```sh
node scripts/seed_demo_emulator.mjs
```

Safe to re-run. It creates three verified accounts (password `ZapDemo!2026`
for all; local emulator credentials only):

| Name         | Email               | Handle         |
| ------------ | ------------------- | -------------- |
| Maya Kapoor  | maya@demo.zap.app   | `@maya_kapoor` |
| Arjun Mehta  | arjun@demo.zap.app  | `@arjun_mehta` |
| Priya Shah   | priya@demo.zap.app  | `@priya_shah`  |

Maya is friends with Arjun and with Priya. Handles use underscores because the
app only accepts `a-z`, `0-9` and `_`. Profile photos are not seeded: the
Firestore rules only allow `https://` photo URLs.

Onboarding completion is stored on each device, not in Firebase, so click
through onboarding once on each emulator/simulator.

## 3. Run the app

Android emulator (reaches the host at 10.0.2.2):

```sh
flutter run --profile --dart-define=FIREBASE_EMULATOR_HOST=10.0.2.2
```

iOS Simulator (shares the host network):

```sh
flutter run --profile --dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1
```

Sign in as Maya on one device and Arjun (or Priya) on the other. Cleartext
HTTP to the host is allowed only in Android debug and profile builds
(`android/app/src/{debug,profile}/res/xml/network_security_config.xml`); iOS
sets `NSAllowsLocalNetworking` in `Info.plist`.
