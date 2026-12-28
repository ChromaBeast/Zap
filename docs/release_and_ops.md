# Release and operations

Single source of truth for shipping Zap and running its backend, and for every
owner-only action. Status as of 2026-12-12, release 1.0.91+102 (tag `v1.0.91`):
backend deployed, Android on the internal track and promoted to closed testing
(alpha), desktop published on GitHub. No production Android release yet.
History of what happened is in [`audit_2027_progress.md`](audit_2027_progress.md).
**[repo]** = verifiable in this repo, **[console]** = Play Console / Firebase / server.

## Release pipeline

1. Raise `version:` in `pubspec.yaml` (including the build number), add the
   changelog `android/fastlane/metadata/android/en-US/changelogs/<build>.txt`,
   merge to `main`.
2. Push tag `v<version>`. It triggers:
   - `.github/workflows/deploy_android.yml`: Fastlane lane `internal`
     (`android/fastlane/Fastfile`) uploads to the internal track and promotes to
     alpha. It also archives Dart debug symbols and uploads them to Crashlytics
     (keyless Workload Identity, service account `crashlytics-symbols@zap-by-sheersh`).
     Release CI sets `ZAP_REQUIRE_NATIVE_CRYPTO=1`.
   - `.github/workflows/deploy_windows.yml` ("Deploy Desktop Artifacts"): Windows
     installer and macOS DMG with signed update feeds; details in
     [`windows_release_checklist.md`](windows_release_checklist.md) and
     [`macos_build.md`](macos_build.md).
3. Android production is promoted manually in Play Console; the Fastfile has no
   `production` lane.
4. Manual builds when CI is not used: `.agent/workflows/build-prod-aab.md`,
   `distribute-dev-apk.md`, `distribute-dev-web.md`. Tester checks:
   [`TESTER_GUIDE.md`](TESTER_GUIDE.md).

Build facts [repo]: `targetSdk = 36`, `minSdk = 28`; manifest strips `AD_ID`,
`allowBackup=false`, BT/Wi-Fi scan `neverForLocation`, `CHANGE_WIFI_STATE`
uncapped (fixed Nearby error 8033), `ACCESS_LOCAL_NETWORK` added,
`SCHEDULE_EXACT_ALARM` removed.

## Backend deploy order

Done 2026-12-12 for `zap-by-sheersh` (indexes with `blockedUsers.blockedUid`
READY, RTDB + Firestore rules, all 22 `social_nudge` functions including the
scheduled `SweepExpiredTransferData`). Reuse when a change adds an index a rule
depends on:
1. `firebase deploy --only firestore:indexes`; wait until the new
   collection-group index is READY.
2. Check existing data against any new rule enum (for example `visibility` must
   be `discoverable_by_exact_email`, `hidden` or `friends_only`).
3. `firebase deploy --only database,firestore:rules,functions`.

Rules tests: `npm run test:rules` in `functions/social_nudge` (needs JDK 21).
Function instance cap: `maxInstances: 50` in `global_options.ts` (`alphaSignup`
keeps 5).

## App Check

Client: `lib/shared/services/firebase/firebase_app_check_setup.dart` activates
Play Integrity (Android) and App Attest with DeviceCheck fallback (iOS). Debug
builds use debug providers; register each debug token under Firebase console >
App Check > Apps > Manage debug tokens. Windows, macOS and web are skipped (no
production provider).

Server: `requireAppCheckWhenEnforced` in `functions/social_nudge/src/auth_guard.ts`
reads `APP_CHECK_MODE` (`off` default, `monitor`, `enforce`). Production runs
`monitor` (set in `functions/social_nudge/.env`): it logs `app_check_missing`
for callers without a token and never rejects. `alphaSignup` (website proxy) is
log-only in every mode.

Do not set `enforce`, or enable console enforcement, until Windows has an
exemption (separate Firebase app without enforcement, or a custom provider):
enforcement is per product, not per platform, and Windows cannot attest. Auth,
rules and the callable rate limits protect desktop meanwhile.
Rollout: (1) register Play Integrity and App Attest/DeviceCheck with the Play
signing SHA-256 (not verified from the repo); (2) watch `app_check_missing` logs
and the App Check dashboard; (3) once mobile traffic is ~100% verified, decide
on enforcement.

## TURN

Zap uses ephemeral Coturn REST credentials from the `GetTurnCredentials`
callable (`functions/social_nudge/src/turn_credentials_callable.ts`); the client
reads credentials only from it. Contract: authenticated callers, rate limited
per uid (30 per 10 minutes, 200 a day); `username` = `<expiryEpochSeconds>:<uid>`; `credential` =
`base64(hmac_sha1(secret, username))`; TTL 1 hour by default (60 s to 2 h).

```bash
cd functions/social_nudge
firebase functions:secrets:set Zap_Turn_secret   # Secret Manager name
firebase deploy --only functions
```

Coturn (`/etc/turnserver.conf`; back it up, then `sudo systemctl restart coturn`;
ports, relay IP and TLS paths stay on the host):

```ini
use-auth-secret
static-auth-secret=<same value as Zap_Turn_secret>
lt-cred-mech
realm=turn.sheershjaiswal.in
fingerprint
no-loopback-peers
no-multicast-peers
no-cli
no-tcp-relay

# Private, shared and link-local peers, cloud metadata included.
denied-peer-ip=0.0.0.0-0.255.255.255
denied-peer-ip=10.0.0.0-10.255.255.255
denied-peer-ip=100.64.0.0-100.127.255.255
denied-peer-ip=127.0.0.0-127.255.255.255
denied-peer-ip=169.254.0.0-169.254.255.255
denied-peer-ip=172.16.0.0-172.31.255.255
denied-peer-ip=192.0.0.0-192.0.0.255
denied-peer-ip=192.168.0.0-192.168.255.255
denied-peer-ip=198.18.0.0-198.19.255.255
denied-peer-ip=240.0.0.0-255.255.255.255
denied-peer-ip=::1
denied-peer-ip=fc00::-fdff:ffff:ffff:ffff:ffff:ffff:ffff:ffff
denied-peer-ip=fe80::-febf:ffff:ffff:ffff:ffff:ffff:ffff:ffff

# Limits. Starting values: size them to the host, see below.
user-quota=12
total-quota=300
max-bps=3000000
# All sessions together, bytes per second. This one is for a 1 Gbit/s host.
bps-capacity=90000000
```

- Do not deny the relay's own public address: when both devices can only use
  the relay, each one's peer is that address. Firewall every other port of the
  host instead. If the VPS has a private address (1:1 NAT), test a relay-only
  transfer after adding the ranges, since `external-ip` maps to it.
- `user-quota` counts allocations per uid: with `use-auth-secret` Coturn drops
  the expiry from the username first. One connection can hold several
  allocations (one per relay URL and transport). `max-bps` is bytes per second
  per session.
- `bps-capacity` is what protects the host: without it, 300 allocations at
  `max-bps` may ask for about 7.2 Gbit/s. Set it to roughly 70% of the uplink
  the provider guarantees, in bytes per second (1 Gbit/s is 125000000). Coturn
  reserves `max-bps` per allocation and refuses new ones (error 486) when the
  capacity is taken, so capacity divided by `max-bps` is how many allocations
  fit at once (30 here, and a connection can hold several). Lower `max-bps` if
  that is too few.
- Credentials are not tied to a transfer session. The app fetches them before
  it opens one, so requiring a session would break released versions; the
  quotas above are what bound relay use.

Static `user=` removed and user DB empty (verified on the host 2026-12-02); the
old static value is in git history and is compromised. Firestore
`app_config/webrtc_turn` is read-only to clients; remove leftover
`username`/`credential` fields there (the client ignores them). A single VPS is
a single point of failure.

## Operations reference

- **Per-route kill switch:** Remote Config `disabled_transfer_routes` (for
  example `nearby_native`; valid ids `lan_socket`, `nearby_native`,
  `nearby_compat`, `webrtc_direct`). Clients pick it up on the next fetch. It
  fails open (if every route is disabled the list is ignored). Keep it empty.
- **Callable quotas** (`functions/social_nudge/src/callable_rate_limit.ts`,
  counters in RTDB `callable_rate/{uid}/...`): people lookup 30/min + 500/day,
  transfer requests 3/min and 30 unanswered per recipient + 300/day, answers
  120/min, transfer sessions 60/min + 1000/day (keepalive and cancel 600/min),
  timing reports 60/min + 1000/day, data export 5/h + 10/day, account deletion
  10/h, handle availability 60/min, friend request 10/min + 50/day +
  100 pending, claim handle 5/min + 20/day, accept/remove/block 30/min each.
- **Minimum-version force update:** code reads Remote Config
  `app_update_android_min_version`; Windows has its own updater.
  `remoteconfig.template.json` still holds `android_minimum_version` =
  `1.0.58+69`, a different key: do not rely on the template. Leave unraised
  until 1.0.91 is in production.
- **Account deletion** also clears RTDB friend mirrors, friends' transfer
  records to the user, block records others hold (via `blockedUid`) and, for a
  verified address, the `alpha_testers` entry. It needs a sign-in from the last
  10 minutes. Rate counters (a time and a count) stay until the sweeper removes
  them about a day later, so deleting an account does not reset its limits. Gaps: block records from before
  `blockedUid` (0 exist in prod, no backfill needed); transfer records from
  non-friend senders, `transfer_sessions` and requests sent into other inboxes
  expire through the sweeper; `nearby_rate/{kind}/{uid}/...` ages out.
- **Hourly sweeper** (`transfer_sweeper.ts`): expired sessions; signaling
  after 1 h; progress rows and unanswered requests after 24 h; finished requests
  past `expiresAt`; request and nearby audit rows after 30 days; rate counters after 25 h.
  Its queries use `.indexOn` in `database.rules.json`, so deploy the rules
  before the functions. Logs: `transfer_sweep_failed` names a tree that could
  not be swept; `database_shallow_read_failed` means it fell back to a slower
  read.
- **Alpha signup:** the website checks consent, the function cannot. Once
  `ALPHA_SIGNUP_PROXY_SECRET` is set both in Vercel and for the functions, set
  `ALPHA_SIGNUP_REQUIRE_PROXY=true` in `functions/social_nudge/.env` and
  redeploy it (`firebase deploy --only functions:alphaSignup`), so that only the
  website can enrol an address. The secret and flag have no effect until then.
- **Production gate:** watch 48 h of a staged rollout (5-10%) before widening:
  crash-free users >= 99%, ANR < 0.47%, crash rate < 1.09%; halt on regression.

## Owner checklist (each item once)

Done: backend deployed and data checked; `APP_CHECK_MODE=monitor`; ephemeral
TURN credentials and static TURN user removed; kill switch and callable quotas;
version/changelog/tag/internal+alpha upload; Crashlytics symbols; manifest and
SDK targets; account-deletion completeness.

### Security and accounts
- [ ] **Blocker for wider testing:** confirm the leaked GCP service-account key
      is revoked (`private_key_id` starts `74713cca999d`,
      `github-actio…@unishare-she…`, project `unishare-sheersh`, in commits
      `9d05e6aa`/`d0e3a8ba`, reachable from local branches `OSS`,
      `claude/mac-data-channel-closed-3e108b`, `claude/release-1.0.84`,
      `fix/transfer-reliability-ui-cleanup`, `wip/snapshot-all`). The project
      was not accessible to the agent session; check IAM keys and audit logs.
- [ ] Add the Play App Signing SHA-1/SHA-256 to Firebase (Google sign-in fails
      only in store builds otherwise). **[console]**

### Play Console (before production) **[console]**
- [ ] Uploaded AAB shows `com.sheersh.zap` (not `.dev`) and name "Zap".
- [ ] Test crash on the internal build shows readable frames in Crashlytics
      (telemetry is opt-in: enable it in Settings first).
- [ ] Smoke test the internal build on real devices with the Play signing key:
      fresh install and onboarding, Google and email sign-in; friend request and
      internet send (WebRTC + TURN); Nearby/LAN between two Android phones
      (including Android 13+ and one Android 9); QR share including camera
      denial; large file with screen off (foreground notification, completes);
      kill app mid-transfer and reopen; upgrade from the previous build keeps
      sign-in, history and settings; Pre-launch report has no new crashes/ANRs.
- [ ] Data safety form (account info, opt-in diagnostics, peer-to-peer files,
      deletion option); privacy policy live at `zap.sheershjaiswal.in/privacy`
      and set in the listing; account deletion in-app plus web `/delete-account`.
- [ ] Foreground service declaration for `FOREGROUND_SERVICE_DATA_SYNC`
      (user-initiated transfer; video if asked); `ACCESS_LOCAL_NETWORK` review;
      Advertising ID = "No"; content rating and target audience 13+/18+.
- [ ] Store listing: descriptions, 512 px icon (`android/play_store_512.png`),
      feature graphic, 4+ screenshots (`android/fastlane/listing_images`, lane
      `listing_images`); support email and website; reviews owner decided.
- [ ] Staged production rollout (see gate above).
- [ ] Shorebird: CI uses `flutter build appbundle`, not `shorebird release
      android`, so this build cannot receive patches. Switch the Fastfile build
      before launch or accept full Play updates for hotfixes.

### Backend and ops
- [ ] Budget alerts (Cloud Billing) and RTDB/Functions usage alerts.
- [ ] Add the `denied-peer-ip` ranges and quotas above to the live
      `/etc/turnserver.conf`, restart, and test a relay-only transfer.
- [ ] TURN bandwidth alert and launch capacity on the Coturn host.
- [ ] Vercel `ALPHA_SIGNUP_PROXY_SECRET` for the website signup proxy,
      then `ALPHA_SIGNUP_REQUIRE_PROXY` (see Alpha signup above).
- [ ] `alpha_testers` retention: no TTL; add a Firestore TTL on `expireAt` or a
      scheduled delete of non-pending entries 90 days after export.
- [ ] Remote Config values checked for launch.
- [ ] Post-launch: per-route transfer failure telemetry, Android device-matrix
      (Firebase Test Lab), `flutter pub outdated` review, App Check enforcement
      (blocked on the Windows exemption).

### Desktop and Apple
- [ ] Windows code-signing certificate: add Actions secrets `WINDOWS_PFX_BASE64`
      and `WINDOWS_PFX_PASSWORD` (installer is unsigned, SmartScreen warns).
- [ ] Windows firewall rule: installer uses `PrivilegesRequired=lowest`, so the
      rule only applies if setup runs elevated; decide on
      `PrivilegesRequiredOverridesAllowed=dialog`.
- [ ] Apple (only if shipping iOS): Push, `remote-notification`, APNs key,
      multicast entitlement, privacy answers, `PrivacyInfo.xcprivacy` in Xcode;
      see [`ios_build.md`](ios_build.md).
- [ ] Legal/website: controller name/address, retention periods, legal bases,
      rights contact, privacy-policy rewrite and age gate (legal sign-off),
      JSON-LD author name, CSP report-only review then enforce, demo-video
      caption/transcript.

## Rollback

1. Play Console: halt the staged rollout.
2. Remote Config `disabled_transfer_routes` for a broken route.
3. Ship a fix with a higher version code (Play cannot roll back a code); raise
   `app_update_android_min_version` only if old builds are harmful.
4. Desktop: publish a higher version; published tags are never overwritten.
5. Backend: redeploy rules/functions from the previous commit.
