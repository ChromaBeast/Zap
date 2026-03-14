# UniShare App Flow Flaws

This document highlights concrete flaws in the current app flow, focused on real abuse paths across auth, discovery, signaling, and transfer.

## Executive risk summary

The highest-risk issues are in Realtime Database authorization and transfer trust:

1. Any authenticated user can read/write other users' transfer requests.
2. Any authenticated user can read/write the global `user_directory`.
3. Device metadata (including `fcmToken` and local IP) is exposed to all authenticated users.
4. Transfer acceptance is trusted from mutable client-side RTDB state, which can be tampered with.
5. Incoming WebRTC file metadata has no enforced size cap, enabling storage/availability abuse.
6. Push-notification nudges can be sent to arbitrary `recipientUid` without friendship checks.

## Findings

## 1) Realtime DB transfer request path is globally writable/readable (Critical)

- Evidence:
  - `database.rules.json:12-14` allows `.read` and `.write` on `users/$uid/transfer_requests/$requestId` for any authenticated user.
  - `lib/core/services/transfer_request_service.dart:77-85, 94-108` trusts this path for request creation and status transitions.
- Abuse path:
  - Any logged-in attacker can create fake requests in someone else's inbox, forge `senderId/senderName`, flip status to `accepted/rejected`, or race legitimate requests.
- Impact:
  - Impersonation, transfer spam, denial-of-service, and sender-side flow manipulation.
- Fix:
  - Restrict writes so only sender can `create` and only recipient can `accept/reject`.
  - Enforce immutable fields (`senderId`, `fileName`, `fileSize`) and strict state transitions in rules.
  - Lock reads to owner (recipient) and sender of that specific request only.

## 2) `user_directory` is writable by all authenticated users (Critical)

- Evidence:
  - `database.rules.json:31-33` grants global auth read/write to `user_directory`.
  - `lib/core/services/transfer_request_service.dart:124-140` uses `user_directory` as trust source for email -> uid.
- Abuse path:
  - Attackers can poison directory entries (email/uid mapping), enabling misrouting, spoofing, or user enumeration abuse.
- Impact:
  - Identity confusion and targeted phishing/social engineering in transfer flow.
- Fix:
  - Deny all client writes to `user_directory`.
  - Populate directory only via trusted backend (Cloud Function/Admin).
  - Add schema validation and canonicalized email keys.

## 3) Sensitive device metadata exposed to all authenticated users (High)

- Evidence:
  - `database.rules.json:7-8` exposes `users/$uid/devices` to any authenticated user.
  - `lib/core/services/device_service.dart:126-133` stores `ipAddress` and `fcmToken` in that path.
- Abuse path:
  - Any account can scrape all users' online status, device names/OS, local IP hints, and FCM tokens.
- Impact:
  - Privacy leak, stalking presence, token abuse surface, and reconnaissance for targeted attacks.
- Fix:
  - Split public presence from private device metadata.
  - Keep `fcmToken` and IP in owner-only node.
  - Expose only minimal presence fields to authorized peers/friends.

## 4) Transfer acceptance is trusted from tamperable RTDB fields (High)

- Evidence:
  - Sender watches recipient request node and trusts `status/acceptedDeviceId` (`remote_share_controller.dart:210-223`).
  - Because transfer request writes are globally allowed (`database.rules.json:13`), attacker can alter these fields.
- Abuse path:
  - Attacker writes `accepted` early/incorrectly to force sender behavior and destabilize transfer flow.
- Impact:
  - Forced connection attempts, user confusion, DoS, and potential misdelivery attempts.
- Fix:
  - Tighten rules (Finding #1).
  - Add signed server-issued transfer session tokens and validate before WebRTC start.
  - Bind acceptance to recipient UID + device ownership server-side.

## 5) No enforced maximum incoming file size (High)

- Evidence:
  - `webrtc_manager.dart:614-619` sets `_expectedSize` from peer metadata; max-size check is commented out.
- Abuse path:
  - Malicious peer advertises/streams huge payloads and forces persistent writes until storage exhaustion.
- Impact:
  - App instability, disk exhaustion, degraded device performance, failed legitimate transfers.
- Fix:
  - Enforce hard caps before accept (per platform + configurable).
  - Reject oversize metadata immediately and log reason.
  - Add free-space preflight checks.

## 6) WebRTC signaling inbox accepts untrusted senders without relationship checks (Medium)

- Evidence:
  - `webrtc_signaling_service.dart:22-37` processes any signaling message under user/device inbox.
  - No friend/pending-request validation is done before processing offers.
- Abuse path:
  - Any actor able to write valid signaling nodes can trigger unsolicited offer handling and prompt loops.
- Impact:
  - Signaling spam and degraded UX; increased attack surface for parser/state machine abuse.
- Fix:
  - Validate sender against active transfer session or friend relationship before handling signaling frames.
  - Drop messages not bound to a known session id.

## 7) Social nudge function allows arbitrary recipient targeting (Medium)

- Evidence:
  - Client sends `recipientUid` directly (`remote_share_controller.dart:735-741`).
  - Cloud Function validates auth identity of sender but does not verify sender-recipient relationship (`functions/social_nudge/lib/index.js:53-63`).
- Abuse path:
  - Any authenticated user can send push nudges to arbitrary known UIDs.
- Impact:
  - Notification spam and harassment channel.
- Fix:
  - Enforce friendship/allowlist checks server-side before sending pushes.
  - Add per-sender+recipient rate limiting and abuse monitoring.

## 8) Broad Android share surface with minimal intake validation (Medium)

- Evidence:
  - `AndroidManifest.xml:56-65` accepts `SEND`/`SEND_MULTIPLE` for `*/*`.
  - `share_service.dart:55-57` directly converts attachments to `File(path)` without URI/path policy validation.
- Abuse path:
  - Malformed or unsupported shared payloads can trigger unstable flows/crashes or repeated failed dispatch attempts.
- Impact:
  - Reliability degradation and potentially exploitable parser edge cases in downstream handlers.
- Fix:
  - Restrict accepted MIME types where practical.
  - Validate URI schemes and resolve through secure content APIs on Android.
  - Apply strict file path and type checks before dispatch.

## 9) Over-broad Firestore user profile readability (Low/Medium, privacy)

- Evidence:
  - `firestore.rules:17` allows any authenticated user to read all `users/{userId}` documents.
- Impact:
  - Authenticated users can enumerate profile fields beyond strict friend-discovery needs.
- Fix:
  - Reduce readable fields or move public directory info to a minimal public profile collection.
  - Keep sensitive profile data owner-only.

## Hardening roadmap (priority order)

1. Lock RTDB rules (`transfer_requests`, `devices`, `user_directory`) with least-privilege semantics.
2. Move identity/directory writes and transfer session issuance to trusted backend functions.
3. Bind transfer flow to server-issued session IDs and verify every signaling/acceptance message against session state.
4. Add file-size and storage guardrails before transfer acceptance and during streaming.
5. Add anti-spam controls to SocialNudge and relationship checks server-side.
6. Tighten Android share intake validation and telemetry for rejected payloads.

## Hardening checklist

**Access control**
- [ ] RTDB `transfer_requests`: sender-only create, recipient-only accept/reject, immutable fields enforced.
- [ ] RTDB `user_directory`: client writes denied; backend-only updates with schema validation.
- [ ] RTDB `devices`: split public presence vs private metadata; lock down `fcmToken` and IP.
- [ ] Firestore `users`: restrict readable fields or move to public profile collection.

**Transfer session integrity**
- [ ] Issue server-signed session IDs and store session state server-side.
- [ ] Verify signaling messages are bound to active sessions before processing.
- [ ] Validate `acceptedDeviceId` belongs to recipient before starting WebRTC.
- [ ] Add rate limits and audit logs for request status transitions.

**File transfer safety**
- [ ] Enforce max file size before accept; reject oversize metadata.
- [ ] Preflight available disk space and handle low-space errors.
- [ ] Cap concurrent transfers and enforce backpressure.
- [ ] Add content hash or chunk hash for resume/integrity checks.

**Notification abuse controls**
- [ ] SocialNudge: require friendship/allowlist check on server.
- [ ] Apply per-sender and per-recipient rate limits with abuse logging.

**Share intake validation**
- [ ] Restrict accepted MIME types where feasible.
- [ ] Validate and resolve Android content URIs securely.
- [ ] Add guardrails for malformed payloads and log rejects.

**Tests and monitoring**
- [ ] Add RTDB/Firestore rules tests for transfer and directory paths.
- [ ] Add integration tests for spoofed request/accept flows.
- [ ] Track transfer failure rates and alert on anomaly spikes.
