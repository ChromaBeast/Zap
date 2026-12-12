# Tester release pre-flight (owner-only steps)

> Status 2026-12-12: 1.0.91+102 is released (backend deployed, Android on internal + alpha, desktop published). Remaining open items: section 1 (key revocation), Play Console forms in section 3, and promoting Android to production. Details in `docs/audit_2027_progress.md` log.

Do these in order. Agents cannot do them. Background and status:
[`docs/audit_2027_progress.md`](audit_2027_progress.md) ("Owner actions required").
Target: version `1.0.91+102`.

## 1. Security first
- [ ] Revoke the leaked GCP service-account key: `github-actio…@unishare-she…`,
      `private_key_id` beginning `74713cca999d`. It exists in old local commits
      `9d05e6aa` and `d0e3a8ba` and may have been pushed through the deleted
      `OSS` branch. In the GCP console go to IAM & Admin, Service Accounts, Keys,
      delete it, then check Audit Logs for use you do not recognise. Create a new
      key only if a workflow still needs one (prefer Workload Identity).
- [ ] Confirm no copy of the key remains on any remote branch or fork.

## 2. Backend (order matters)
- [ ] Deploy order: see "Owner actions" item 1 in `audit_2027_progress.md`
      (indexes, wait for `blockedUsers.blockedUid`, migrate `visibility` values,
      then `database,firestore:rules,functions`).
- [ ] Backfill `blockedUid` on old `blockedUsers` docs.
- [ ] Set `APP_CHECK_MODE=monitor` (not `enforce`; it would lock out Windows, see `docs/app_check_rollout.md`).
- [ ] Vercel: set `ALPHA_SIGNUP_PROXY_SECRET`.
- [ ] Remote Config: `disabled_transfer_routes` empty. `android_minimum_version`
      in `remoteconfig.template.json` is stale (`1.0.58+69`); do not raise it to
      force testers. Recommended: leave it until 1.0.91+102 is live on the
      production track, then raise it only if an old build is harmful.

## 3. Firebase / Play
- [ ] Play Console: Data safety form, dataSync foreground-service declaration,
      `ACCESS_LOCAL_NETWORK` review, `/delete-account` URL.
- [ ] Add Play App Signing SHA-1/SHA-256 to Firebase (otherwise Google sign-in fails only in store builds).
- [ ] Budget and usage alerts (`docs/ops_checklist.md`).

## 4. Apple (only if shipping iOS to testers; not recommended yet)
- [ ] Xcode, `PrivacyInfo.xcprivacy` under Runner; Push + `remote-notification`; APNs key;
      multicast entitlement; encryption answer; App Store privacy answers.

## 5. Build and upload (run these yourself)
- [ ] Optional but recommended: add `WINDOWS_PFX_BASE64` + `WINDOWS_PFX_PASSWORD` repo secrets (code-signing cert). Without them the Windows installer is unsigned and shows a SmartScreen warning. Android release secrets are all present.
- [ ] Review and commit the working tree, then tag from `main`:
      `git tag v1.0.91 && git push origin v1.0.91`; `deploy_android.yml` builds and uploads to internal, then closed.
- [ ] Manual alternative: `.agent/workflows/build-prod-aab.md`
      (`flutter build appbundle --release --flavor prod`; needs `android/key.properties`).
- [ ] Dev APK for a small group: `.agent/workflows/distribute-dev-apk.md`.
- [ ] Dev web: `.agent/workflows/distribute-dev-web.md`.

## 6. Smoke test the uploaded build
Use `docs/TESTER_GUIDE.md` plus the internal-track list in
`docs/play_store_launch_checklist.md`: fresh install and sign-in with Play
signing, friend request and internet send, nearby send between two phones,
QR, upgrade from 1.0.90, check Crashlytics symbols and the Play pre-launch report.

## 7. Rollback
1. Halt the rollout in Play Console.
2. Set `disabled_transfer_routes` in Remote Config for a broken route.
3. Ship a fix with a higher version code (Play cannot roll back a code).
4. Backend: redeploy the previous rules/functions from the prior commit.
