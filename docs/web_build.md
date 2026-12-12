# Browser build and persistence setup

Use the Flutter SDK compatible with this checkout (CI uses 3.50.1, see
`FLUTTER_VERSION` in `.github/workflows/pr_checks.yml`) and run `flutter pub get`
after dependency changes. Python 3 is useful for local serving; Dart performs
asset setup. No Firebase CLI login or hosting publication is needed to build.

## Firebase web app options

Register a **Web app** in the intended Firebase project. Copy its public app
options from Firebase Console into a local JSON file. Supply the actual
Realtime Database URL too; Zap uses RTDB for signaling. Example shape:

```json
{
  "FIREBASE_WEB_API_KEY": "your-public-web-api-key",
  "FIREBASE_WEB_APP_ID": "1:your-sender-id:web:your-app-id",
  "FIREBASE_WEB_MESSAGING_SENDER_ID": "your-sender-id",
  "FIREBASE_WEB_PROJECT_ID": "your-project-id",
  "FIREBASE_WEB_AUTH_DOMAIN": "your-project-id.firebaseapp.com",
  "FIREBASE_WEB_DATABASE_URL": "https://your-database-url",
  "FIREBASE_WEB_STORAGE_BUCKET": "your-storage-bucket"
}
```

The first six fields are required. Storage bucket and
`FIREBASE_WEB_MEASUREMENT_ID` are optional. These are public client options;
never put service-account keys or hosting credentials in this file.
`firebase_platform_options.dart` selects these options on web while preserving
the generated native FlutterFire configuration. The messaging service worker
receives the same configuration through a generated JS asset.

Enable the authentication providers used by Zap and add your deployed host to
Firebase Authentication's authorized domains. Add `localhost` explicitly for
local auth testing if absent. The existing project's Auth, Firestore, RTDB,
Cloud Functions and Remote Config setup must be accessible to this Web app.
Remote operations remain subject to the deployed project's rules; this build
workflow does not change or deploy security rules.

## Build

Run from the repository root:

```sh
dart run scripts/build_web.dart --dart-define-from-file=/absolute/path/firebase-web.json
```

Additional Flutter build flags are forwarded, for example `--base-href=/zap/`.
The wrapper validates the required Firebase fields, runs
`dart run scripts/prepare_web.dart`, generates `firebase-web-config.js`, and
runs `flutter build web --no-pub`. It writes only local build assets.

The preparation script resolves the current `sqlite3` and `drift` package
versions through Dart's package resolution. It downloads `sqlite3.wasm` from
the **exact matching sqlite3.dart official GitHub release**, validates the
WebAssembly header and release SHA-256 digest, then compiles the handwritten
`web/drift_worker.dart` using the app's resolved Drift dependency. Generated
worker and SQLite runner assets are regenerated without hand editing.
Generated assets, compiler sidecars and configuration are ignored by Git.
`web/drift_assets.json` records versions and the
SQLite digest for the build. Network access to GitHub's public release API
and asset host is required (cached SQLite is reused when its digest matches).

`pr_checks.yml` currently runs only a bare `flutter build web --no-pub` compile
check, not this wrapper. `.agent/workflows/distribute-dev-web.md` also uses a
bare `flutter build web` before `firebase deploy --only hosting:app`
(Firebase Hosting target `app` serves `build/web`, see `firebase.json`); a
deployable build needs the wrapper above, otherwise the SQLite/Drift assets and
`firebase-web-config.js` are missing.
Archive the complete `build/web/` directory, including `sqlite3.wasm`,
`drift_worker.dart.js`, `drift_assets.json`, and `firebase-web-config.js`.
A bare `flutter build web` does **not** generate these assets or validate
Firebase options; compilation alone is insufficient to validate browser startup.

## Serving and deployment requirements

The first web version supports sign-in, friends, and encrypted account-based
file sharing with Zap apps. Browser receives are limited to **128 MiB per file**
to bound memory use; files download after integrity verification. Keep the tab
open throughout transfers. Folder picking, native nearby Bluetooth/LAN/hotspot
discovery, native installers, and background receiving are unavailable in web.
Browser downloads choose the destination and handle duplicate names. Transfer
history persists, but browser file selections must be picked again after reload.

For a root-path local smoke test:

```sh
python3 -m http.server 8787 --directory build/web
```

Use `http://localhost:8787/`. Production hosting must use HTTPS and rewrite
application routes to `index.html`, while serving existing files directly.
SQLite requests must return WebAssembly (`application/wasm`) and the worker
must return JavaScript (`text/javascript` or `application/javascript`), never
the SPA fallback HTML. Assets resolve against Flutter's `<base>` so they work
on deep links and at a configured subpath. Keep assets and app builds together
when deploying to avoid stale worker protocols.

Drift chooses persistent storage based on available browser APIs: IndexedDB
works without isolation headers; OPFS modes can require
`Cross-Origin-Opener-Policy: same-origin` and
`Cross-Origin-Embedder-Policy: require-corp` plus compatible headers on external
resources. Test Firebase auth redirects/popups and Flutter renderer/font loads
before enabling isolation headers. Local HTTP localhost is a secure context;
plain HTTP on a LAN IP is not. Private browsing, storage blocking, quota limits,
and browser eviction can prevent or clear persistence. A console diagnostic
identifies the selected Drift implementation and warns on an in-memory fallback.

Smoke-test a rendered auth/onboarding screen, database writes across reload,
and deep-link asset loading. A standalone, Firebase-free smoke harness opens
the production Drift connection in an isolated database:

```sh
dart run scripts/prepare_web.dart
flutter build web --no-pub --target=integration_test/browser_persistence_smoke.dart --output=/tmp/zap-browser-smoke
python3 -m http.server 8790 --directory /tmp/zap-browser-smoke
```

Open `http://localhost:8790/?stage=write`, wait for `PASS`, then navigate to
`http://localhost:8790/?stage=read` and verify the row survived the reload.
The read step drops its test table. This harness requires browser storage
and reports a failure if Drift can only open an in-memory database.

Browser startup does not establish end-to-end
transfer readiness. Native nearby discovery, background execution and host
filesystem access require their own platform capability paths. Browser push
also needs supported browser APIs, HTTPS and a Firebase web-push VAPID key;
service-worker config alone does not enable push.
