# TURN Hardening Rollout

This repo now supports ephemeral Coturn REST credentials via the
`GetTurnCredentials` callable. The Coturn server should run shared-secret auth,
but the safest rollout keeps the legacy static `user=` entry temporarily until
the updated app build is fully deployed.

## Firebase Functions

Set the shared secret in Firebase Secret Manager for the Functions codebase:

```bash
cd functions/social_nudge
firebase functions:secrets:set UNISHARE_TURN_SHARED_SECRET
firebase deploy --only functions
```

The callable contract is:

- callable: `GetTurnCredentials`
- auth required: yes
- username format: `<expiryEpochSeconds>:<uid>`
- credential format: `base64(hmac_sha1(shared_secret, username))`

## Coturn Config

Enable shared-secret auth on the server:

```ini
listening-port=3478
tls-listening-port=5349
listening-ip=0.0.0.0
relay-ip=10.0.0.121
external-ip=80.225.198.46/10.0.0.121

realm=turn.sheershjaiswal.in
fingerprint
lt-cred-mech
use-auth-secret
static-auth-secret=<same secret as UNISHARE_TURN_SHARED_SECRET>

cert=/etc/letsencrypt/live/turn.sheershjaiswal.in/fullchain.pem
pkey=/etc/letsencrypt/live/turn.sheershjaiswal.in/privkey.pem

min-port=49152
max-port=65535

stale-nonce=600
no-loopback-peers
no-multicast-peers
no-cli

log-file=/var/log/turnserver/turn.log
simple-log
verbose
```

During the transition, keep the legacy static user in place so older app builds
continue to work:

```ini
user=<legacy-username>:<legacy-password>
```

After the new app build that uses `GetTurnCredentials` is fully rolled out and
validated in production, remove the static user entry entirely. Never commit the
real legacy username or password; the value that was previously in this file is
in git history and must be treated as compromised (remove it from Coturn).

## VPS Apply Steps

```bash
sudo cp /etc/turnserver.conf /etc/turnserver.conf.bak
sudo nano /etc/turnserver.conf
sudo systemctl restart coturn
sudo systemctl status coturn
sudo ss -lntup | grep -E ':(3478|5349) '
```

## App Rollout Order

1. Deploy the Firebase callable with `UNISHARE_TURN_SHARED_SECRET`.
2. Update Coturn to `use-auth-secret` with the same secret while keeping the
   old static `user=` entry temporarily.
3. Deploy the Flutter app build that fetches callable TURN credentials.
4. Remove the old static `user=` entry from Coturn after the updated app build
   is confirmed.
5. Remove any old TURN `username` and `credential` values from Firestore
   `app_config/webrtc_turn`. The Flutter client now ignores them.

## Notes

- TURN URLs can remain in Firestore or dart-defines. They are not secrets.
- The Flutter client now gets TURN credentials only from `GetTurnCredentials`.
- Old `UNISHARE_TURN_USERNAME` / `UNISHARE_TURN_CREDENTIAL` dart-defines and
  Firestore `username` / `credential` fields are obsolete.
- This change improves auth but does not address HA by itself. A single VPS is
  still a single point of failure.
