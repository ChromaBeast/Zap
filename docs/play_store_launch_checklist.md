# Play Store production launch checklist

Minimum set of actions before promoting Zap (Android, `prod` flavor) to the
Production track. Everything else in the backlog can ship later via updates.

Snapshot taken 2026-12-02 on `origin/main` @ `de43c5ce` (latest), three commits
after the `v1.0.82` tag; `pubspec.yaml` version `1.0.82+93`. Legend: **[repo]** = verified in this repo,
**[console]** = must be checked in Play Console / Firebase / server.

Already in good shape (no action): `flutter analyze lib` clean, Dart code-size
guardrail passing, R8 + resource shrinking on, Dart obfuscation on, `allowBackup=false`,
AD_ID permission stripped, BT/Wi-Fi scan flagged `neverForLocation`,
release CI fails if native crypto is missing, signing secrets cleaned up after
the CI run, force-update and per-route kill switch exist in Remote Config.

---

## P0 — Blockers (do before pressing "Release to production")

### Release build & version
- [x] Version bumped to `1.0.87+98` (`v1.0.86` / `+97` was already tagged
      and shipped by CI; Play rejects a reused version code). **[repo]**
- [x] `98.txt` changelogs added in `en-US` and `en-GB`: smaller installs,
      smoother internet sends of documents, lighter QR scanner. **[repo]**
- [x] `v1.0.87` tagged; the Dec 3 deploy run uploaded it to internal. **[repo]**
- [x] `1.0.88+99` with `99.txt` changelogs: plain-language error messages,
      wrapping email field, in-app rating prompt. **[repo]**
- [x] `v1.0.88` tagged from `main`. **[repo]**
- [x] `1.0.89+100` with `100.txt` changelogs: fixes friend sends failing
      with a permission-denied error, mostly after "Send again". **[repo]**
- [ ] Merge the version bump, then tag it from `main`
      (`git tag v1.0.89 && git push origin v1.0.89`) so the
      `deploy_android.yml` workflow builds the signed AAB and uploads to
      internal → closed (alpha). **[repo]**
- [ ] Confirm the CI run passed and the AAB in Play Console shows
      `com.sheersh.zap` (not `.dev`) and app name "Zap". **[console]**

### Crash visibility (otherwise you are flying blind after launch)
- [x] Dart debug symbols: `deploy_android.yml` now archives
      `build/debug-info/prod` as a 90-day artifact and uploads it to
      Crashlytics after the Fastlane step. **[repo]**
- [x] Keyless Google auth for the upload (no secret): service account
      `crashlytics-symbols@zap-by-sheersh` (Crashlytics Admin only),
      Workload Identity pool `github` / provider `zap-repo` (accepts only
      `.github/workflows/deploy_android.yml` in `ChromaBeast/Zap`), and the repo's `workloadIdentityUser` binding on the
      service account are set up. **[console]**
- [ ] First release run: confirm the "Upload Dart debug symbols to
      Crashlytics" step passes in the `v1.0.87` workflow run. **[repo]**
- [ ] Trigger a test crash on the prod build (internal track) and confirm it
      appears in Crashlytics with readable frames. **[console]**

### Smoke test the exact AAB (internal track, real devices)
Install from the internal-testing link, not `flutter run`.
- [ ] Fresh install → onboarding → sign in (Google/email) works with the
      **Play signing** key (add Play App Signing SHA-1/SHA-256 to Firebase,
      otherwise Google sign-in fails only in the store build). **[console]**
- [ ] Friend request → accept → send a file over internet (WebRTC + TURN).
- [ ] Nearby / LAN send between two Android phones, incl. Android 13+ (Nearby
      Wi-Fi permission) and one older device (minSdk 28 / Android 9).
- [ ] QR share (camera permission prompt and denial path).
- [ ] Large file (≥1 GB) with screen off / app backgrounded — foreground
      service notification shows and transfer completes.
- [ ] Receive the same file twice in a row — no duplicates (regression for #84).
- [ ] Kill app mid-transfer and reopen — no crash, history is sane.
- [ ] Upgrade test: install current production/closed build, then update to
      the new build — sign-in, history and settings survive (Drift migration).
- [ ] Check Play Console **Pre-launch report** for crashes, ANRs and
      accessibility warnings on the uploaded build. **[console]**

### Play Console policy forms (most common rejection causes)
- [ ] **Data safety form** matches reality: account info (Firebase Auth),
      device IDs/diagnostics (Crashlytics, Analytics), files transferred
      peer-to-peer (encrypted in transit; say whether any copy touches your
      servers), data deletion option. **[console]**
- [ ] **Privacy policy URL** set in the listing and live at
      `zap.sheershjaiswal.in/privacy`; it must cover Crashlytics, Analytics,
      camera, nearby devices, and account deletion. **[console]**
- [ ] **Account deletion**: Play requires an in-app path *and* a web URL to
      request deletion for apps with sign-in. Confirm both exist and work. **[console]**
- [ ] **Foreground service declaration** for `FOREGROUND_SERVICE_DATA_SYNC`
      (Android 14+): describe the user-initiated file transfer and attach a
      short video if asked. **[console]**
- [ ] **Advertising ID** declaration = "No" (AD_ID is removed in the manifest). **[console]**
- [ ] Content rating questionnaire done; target audience set to 13+/18+
      (a file-sharing app with friends should not target children). **[console]**
- [ ] Target API: `targetSdk = 36` meets the current Play requirement. **[repo]**

### Backend ready for real traffic
- [ ] Firebase **Blaze budget alert** + RTDB/Functions usage alerts set (listed
      as "Console: add" in `docs/ops_checklist.md`). **[console]**
- [x] TURN server: static `user=` credential removed. Verified 2026-12-02 on
      the Coturn host: only `use-auth-secret` + `static-auth-secret`, no
      `user=` lines, empty user DB. The old value in git history is now dead.
      **[console]**
- [ ] TURN server: bandwidth alert added and enough capacity for launch spike
      (`docs/turn_hardening.md`). **[console]**
- [ ] Deploy current Firestore/RTDB rules and functions from `main`
      (`firebase deploy --only firestore:rules,database,functions`) and
      confirm they match the repo. **[console]**
- [ ] Remote Config: `app_update_android_min_version` set to a version that
      does *not* force-update everyone by accident; `disabled_transfer_routes`
      empty. **[console]**
- [ ] App Check: register Play Integrity with the Play signing SHA-256 and set
      `APP_CHECK_MODE=monitor` (**not** `enforce` — it would lock out Windows;
      see `docs/app_check_rollout.md`). **[console]**

---

## P1 — Do during rollout

- [ ] Release to production as a **staged rollout** (start 5–10%), not 100%.
      There is no `production` lane in the Fastfile; promote manually from
      closed testing in Play Console. **[console]**
- [ ] Watch for 48 h before widening: Crashlytics crash-free users (aim
      ≥ 99%), Play Vitals ANR rate (< 0.47%) and crash rate (< 1.09%),
      transfer-failure reports. Halt rollout if any regress. **[console]**
- [ ] Store listing: short + full description, 512 px icon
      (`android/play_store_512.png`), feature graphic 1024×500, at least 4 phone
      screenshots of the current UI (home changed in #85, colours in #83). **[console]**
- [ ] Support email and website set in the listing; reply-to-reviews owner decided. **[console]**
- [ ] **Shorebird:** the CI builds with `flutter build appbundle`, not
      `shorebird release android`, so this build cannot receive code-push
      patches. Either switch the Fastfile build to `shorebird release android`
      before launch, or accept that hotfixes need a full Play update. **[repo]**

---

## P2 — Safe to defer (post-launch backlog)

- Per-route transfer failure telemetry (only WebRTC phase timings today).
- Android device-matrix transfer tests in Firebase Test Lab.
- App Check enforcement (blocked on a Windows exemption).
- `x86_64` native crypto: the AAB only ships `android-arm` / `android-arm64`,
  so the x86_64 Rust target in CI is unused; fine for phones.
- 11 dependencies have newer versions outside current constraints
  (`flutter pub outdated`) — upgrade after launch, not before.
- ~~In-app review prompt (`in_app_review`) to boost early ratings.~~ Done in 1.0.88: asks after the 3rd successful transfer, at most every 90 days.

---

## Rollback plan (write down before launch)

1. Play Console → halt staged rollout (stops new installs of the bad build).
2. Remote Config kill switch: `disabled_transfer_routes` for a broken route.
3. Ship a fix with a higher version code (Play cannot roll back a version
   code); bump `app_update_android_min_version` only if old builds are harmful.
