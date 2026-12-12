# Transfer architecture notes

Trimmed on 2026-12-12 (v1.0.91+102). The original 2026 analysis was mostly a
list of performance fixes that are now done or removed; its code samples and
the Blip comparison were dropped. What remains is the current route model, the
non-obvious designs worth knowing, and the open items.

## 1. Routes

`AutoTransferOrchestrator` probes and ranks these transports; scores come from
`lib/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart`
and `smart_transfer_transport_remote.dart`. `SmartTransferCoordinator` drives
route selection and `TransferRouteQualityCache` persists route success history.

| Route | Class | Score |
|---|---|---|
| LAN socket (same account) | `LanDirectTransportService` | 100 |
| Nearby native (Android Nearby Connections) | `NearbyNativeTransportService` | 82 |
| Nearby compat (UDP discovery + HTTP, encrypted) | `LocalNearbyService` / `offline_nearby/` | 72 |
| WebRTC remote | `WebRTCManager` | 25 |

Cancellation goes through `TransferCancelRouter`
(`.../transfer/cancel/transfer_cancel_router.dart`). Each transport registers a
canceller, injected by `AuthenticatedSessionBinding` and the background isolate,
and `NotificationService` passes the Cancel action's `transferId` to the router.

Security of the nearby compat route: `security_audit_nearby_transport.md`.
WebRTC key exchange: `security_audit_nearby_transport.md` section 7.

## 2. Designs worth knowing

### 2.1 Hashing off the main thread
`lib/shared/utils/transfer_checksum.dart` hashes files of 10 MB or more in a
background isolate with progress. Nearby native sends a file at once and hashes
alongside it for peers that advertise `deferredHashCap` (`_queueDigest` in
`nearby_native_transport_service_digest.dart`); legacy peers get the checksum up
front.

### 2.2 LAN Direct streaming, bundles and resume
- For protocol v2 receivers the sender hashes on a worker isolate while sending
  and ships the digest in a `file_trailer` frame after the bytes
  (`StreamingFileDigest`, `lan_direct_transport_service_send_bytes.dart`). The
  hello frame says `version: 1` and offers `maxVersion: 2`, so v1 receivers still
  work; for them the sender pre-hashes file N+1 while sending file N.
- Protocol v3 bundles runs of files up to 1 MB (at most 64 files, 16 MB) into
  one `bundle_offer` with one decision and one result frame
  (`lan_direct_transport_service_send_bundle.dart`, receive side
  `lan_direct_transport_service_receive_bundle.dart`). Large files use up to three sockets; small files
  and bundles stay on the first, because in parallel they ran about 4x slower per
  file on loopback (cause not identified). Benchmark:
  `test/features/transfers/shared/services/lan_direct_throughput_benchmark_test.dart`
  (run with `--run-skipped`). Loopback numbers: first byte 5.8 s to 0.14 s on a
  cold 1 GB file; 3 x 300 MB from 176 to 365 MB/s. Bundle gains cannot show on
  loopback.
- Resume (WebRTC and LAN Direct): offers carry a `resumeKey` (SHA-1 of the
  sender's path, relative path, size and mtime). The receiver keys the `.part`
  file by it, keeps it when an attempt drops (not on cancel or checksum failure)
  and answers the next offer with its length as the offset. Partials older than
  7 days are swept once per run. Older peers ignore the key and restart.
- A LAN batch that loses its connection reconnects up to 3 times (1 s, 3 s, 8 s,
  `retryDelays`) and resends only unfinished files. Receiver refusal, checksum
  failure and cancel are not retried. Known edge: a drop after the receiver saved
  a file but before its result arrived resends it, and the duplicate-name policy
  applies.
- A LAN batch reuses one socket for every file in it. Throttling: RTDB progress
  writes are limited to one per 1500 ms, with a separate 100 ms UI throttle
  (`transfer_progress_helpers.dart`).

### 2.3 Encrypted LAN fast path for friends (WebRTC, native)
A friend transfer on the same Wi-Fi used to stay on SCTP, because LAN Direct is
same-account and plaintext. Now a session that advertises `lanFastPath` and is
`lanOptimized` moves file bodies over a direct TCP socket negotiated on the
already-keyed data channel. Code is in `webrtc/lan/` under
`lib/features/transfers/shared/services/networking/`.

- Only cross-account (so already app-layer encrypted), native, uncompressed
  transfers of at least 4 MB are offered. Just before `accept`, the receiver
  binds a one-shot listener and sends `lan_upgrade_offer {id, host, port, token}`
  (32 random bytes). Peers without the feature flag never see an offer.
- The sender dials within 1.5 s (private or link-local IPv4 hosts only). Each
  side proves it holds the token with an HMAC, so the token never crosses the
  plain socket. It is single use; a wrong proof is refused (3 strikes closes the
  listener) and the listener closes after one connection or 5 s.
- Socket key = HKDF-SHA256(transfer key, salt = token, info
  `webrtc-lan-fastpath-v1`), separate from the channel key. Frames are the same
  AES-GCM frames from `WebRTCChunkCipherPool` with the same AAD binding and the
  shared chunk counter, length-prefixed on the socket. Control messages
  (metadata, accept, end, cancel) stay on the channel. No trust is added beyond
  the WebRTC session.
- The receiver sends `lan_ack` every 8 frames; the sender keeps up to 32
  unacknowledged plaintext chunks. Before `end` the sender sends `lan_flush {n}`
  and waits for the matching ack.
- If the dial fails nothing changes. If the socket drops or stalls (10 s without
  an ack) the receiver reports `lan_fallback {next}`; the sender re-seals the
  unacknowledged chunks under the channel key from index `next` and continues on
  the channel.
- Not measured on real hardware. Tests cover upgrade, wrong or reused token,
  connect failure, mid-file drop and an old peer.

### 2.4 Receive-side safety
Auto-accept rules (`AutoAcceptGuard`, per-friend trust, `quickAccept` default
`false`) are described in `security_audit_nearby_transport.md`. Receiver-side
failures offer "Copy resend request" because every transport is started by the
sender (`transfer_progress_item_recovery.dart`); progress labels show
"Calculating…" and "Stalled" instead of a bogus ETA.

## 3. Removed or superseded

- `TransferPipeline`/`TransferFileQueue` (never wired in; commit `952a8f84`),
  `LanConnectionPool` (commit `8cacd25c`) and `TransferStateManager` were
  removed as dead code.
- Peer discovery timeout was raised from 1.2/1.5 s to 2.5 s
  (`nearby_native_transport_service.dart`, `offline_nearby_matching.dart`).
- `TransferFeedbackService` provides haptics for transfer events
  (`.../transfer/feedback/transfer_feedback_service.dart`); transfer telemetry is
  in `.../transfer/telemetry/transfer_telemetry_service.dart`.

## 4. Open items

- **Unified transfer list.** `NearbyNativeTransportService`,
  `LanDirectTransportService` and `LocalNearbyService` each keep their own
  `activeTransfers`; only cancellation is centralized.
- **Prioritization and concurrency.** All transfers are treated equally, and a
  large file can hold up small ones in a batch.
- **Route per batch.** The route is chosen once per batch; there is no mid-batch
  switch if it degrades.
- **Bandwidth adaptation.** Chunk sizes are fixed.
- **Recovery job expiry** (`offline_nearby_recovery.dart`): a 15-minute expiry
  exists for one path (`expiresAt`); a general TTL for stale recovery jobs was
  not verified.
- **Background transfer service** beyond the current Android implementation.

## 5. Measuring Nearby Connections strategies (two Android phones)

`NearbyNativeTransportService` ships with `P2P_CLUSTER`. `P2P_POINT_TO_POINT`
is designed for the highest-bandwidth link but allows one connection at a time,
and both phones must use the same strategy to discover each other, so it cannot
replace the default until it is measured. Release builds ignore the switch
(`nearby_native_strategy.dart`). Throughput for either strategy is
**unmeasured** until this is run.

Build (debug or profile only, same value on both phones):

```bash
flutter run --dart-define=ZAP_NEARBY_STRATEGY=point_to_point   # or cluster / star
```

Procedure:

1. Turn Wi-Fi off on both phones (Bluetooth and location on) so Nearby cannot
   fall back to a shared access point; repeat once with both on the same Wi-Fi.
2. Use one large file (about 500 MB to 1 GB), the same for every run.
3. Install the cluster build on both, send A to B, then B to A. Repeat 3 times.
4. Install the point-to-point build on both and repeat step 3.
5. Filter logs with `adb logcat | grep NearbyNativeTransport`.

Record per run: strategy, direction, file size, Wi-Fi on/off, distance, phone
models and Android versions, and from the log lines `connection ... connectMs=`
and `payload ... seconds=... MiB/s=`. The plugin does not expose Nearby's
bandwidth or medium upgrade events, so the medium is inferred: roughly 20+ MiB/s
suggests a Wi-Fi Direct or hotspot upgrade, a few MiB/s or less suggests
Bluetooth. Also note failures, reconnects and whether discovery resumed after a
transfer (point-to-point pauses advertising and discovery while linked).

## 6. Route selection UX

Transparency layer is implemented; the `RoutePreference` setting is open.

- **Selection.** `AutoTransferOrchestrator.send` probes transports in parallel
  (~1.8 s cap), ranks by static score adjusted by `TransferRouteQualityCache`
  (10-minute TTL), then tries them in order; the first success wins, and
  fall-through is the LAN-to-WebRTC fallback. `SmartTransferCoordinator.sendToDevice`
  tries a cached LAN endpoint first. Same-network detection:
  `DeviceService.isLikelySameLocalNetwork` and `currentNetworkHintHash`.
  Windows hosts and sends LAN TCP but receives via WebRTC, so route choice must
  respect receiver capability.
- **Done.** `ActiveTransfer.routeLabel` (`LAN Direct`, `Nearby`,
  `Internet · Relay`, `Internet · Direct`) set by producers and shown in the
  progress row; pre-send `Direct · faster` pill (`PickerTarget.directReady` in
  `device_picker_section.dart`); one rate-limited fallback toast when the
  second-ranked route was needed (`_lastFallbackToastAt`); a one-shot system
  notice when `LanDirectTransportService.startHosting` fails.
- **Open: `RoutePreference { automatic, preferDirect, internetOnly }`** (no
  such type in `lib/`). `automatic` = today's scoring; `preferDirect` adds +25 to
  direct transports but still falls through; `internetOnly` unregisters direct
  transports. Hook: `_buildTransports()` in
  `smart_transfer_coordinator_extension.dart`; surface: Transfers settings card.
- **Open: discovery unification** between nearby presence and friend-device lists.
- **Non-goals:** manual per-transfer transport picker; receive-side route negotiation.
- **Manual checks:** same-Wi-Fi phone to PC shows the badge and `LAN Direct`,
  killing the LAN server mid-attempt triggers the fallback toast and an
  `Internet ·` row; remote friend shows no badge and no spurious toast; a bind
  conflict on the LAN port notices once, not per reconnect.

## 7. Interruption and progress regressions (fixed)

A Mac sender log showed a 285 MB APK stopping at 172 MB when the data channel
closed while the peer still reported connected. Four independent bugs were fixed
and have regression tests:

- An incoming ICE-restart offer reset the whole peer and channel; renegotiation
  now reuses the open channel (file sink, digest and encryption state kept),
  while session validation still precedes it.
- Reusing a retained connection left its idle-expiry timer running; reuse now
  removes it from the idle cache and cancels the deadline.
- Cloud progress overwrote newer local byte counts; receivers advance from
  received bytes and senders keep their local count.
- Updating actions re-inferred an explicit phase from its label; action-only
  copies now keep the phase.

Checks (`flutter test --no-pub`): `webrtc/webrtc_signaled_peer_workflow_test.dart`,
`webrtc/webrtc_receive_workflow_test.dart`,
`transfer/direct/direct_transfer_service_test.dart`,
`remote_share/controllers/remote_share_request_lifecycle_test.dart`,
`friend_share/controllers/friend_share_receive_test.dart`,
`test/shared/models/active_transfer_test.dart`.
**Open:** repeat the large-APK Mac to Android transfer with logs from both
devices; no record shows it was done. These fixes do not prove every native
SCTP/ICE failure is resolved.

## 8. LAN / NSD real-device verification runbook

No pass/fail record exists in the repo; treat the check as not recorded.
Covers `LanDiscoveryService`, `LanDirectTransportService`,
`SmartTransferRoutePlanner` (`smart_transfer_route_planner.dart`) and the route
diagnostics. Run at least: Android to Android, Android to Windows, same account
same Wi-Fi, same account different networks, and stale discovery. Builds need the
NSD code; Windows Defender Firewall must allow the app.

Expected routing: LAN is chosen only for a same-account device likely on the same
network, advertising LAN capability, with a live NSD endpoint. Same-account
targets: Android `lan_socket`, `nearby_native`, `nearby_compat`, `webrtc`;
Windows `lan_socket`, `webrtc`. Friends: Android `nearby_native`,
`nearby_compat`, `webrtc`; Windows `webrtc`. Verify against the planner and
`smart_transfer_transport_adapters.dart` before recording a failure.

| # | Case | Pass |
|---|---|---|
| 1 | Receiver advertises (launch, sign in) | One `_zap._tcp` service `Zap-...` (`_serviceNameFor`), non-zero port, TXT `deviceId`, `ownerTag`, `version`, `display`, no duplicates |
| 2 | Sender resolves B on same Wi-Fi | Fresh endpoint for the right owner/device, no manual IP |
| 3 | Planner chooses LAN | Diagnostics show route `lan`, nothing tried first |
| 4 | Send small, medium (5 MB), large (100 MB+), batch of 5-20 | Completes over `lan_socket`, route recorded in history, plausible throughput |
| 5 | Break discovery (AP isolation, stop advertising) | LAN not selected, next route used |
| 6 | Close B's socket before first byte | Fallback attempted, toast shown, clear result, no loop on a dead endpoint |
| 7 | Cut Wi-Fi mid-transfer | No mid-stream reroute; batch retries the same route up to 3 times, then fails clearly; manual retry works |
| 8 | Sign out on B / stop hosting | B stops advertising, A drops the endpoint, LAN not selected |
| 9 | Sign in again / relaunch B | Exactly one new advertisement; LAN works again |

Record per case: platforms and versions, network and SSID, account relationship,
observed route and subtype (`lan`, `lan_socket`, `nearby_native`,
`nearby_compat`, `webrtc_direct`, `webrtc_relay`), fallback used, throughput,
result and screenshots/logs. Done when cases 1-9 pass on one Android-to-Android
and one Android-to-Windows same-LAN run and failures have owners.

## 9. Retired cloud Nearby (cleanup item)

The client no longer uses cloud Nearby: it does not write `discovery/*` or call
`GetNetworkHint`, and `database.rules.json` marks `discovery` retired
(`.read`/`.write` false). Non-friend nearby sharing uses LAN discovery
(`offline_nearby/`). The server side is still deployed:
`functions/social_nudge/src/network_hint.ts` (HMAC with
`ZAP_NETWORK_HINT_SECRET`), `network_hint_callable.ts`, the `nearby`
authorization mode in `transfer_access.ts` (can never succeed with nothing
writing `discovery/` entries) and the `discovery/` sweep in
`transfer_session_cleanup.ts`. **Open:** remove these together if cloud Nearby
is not returning; until then the secret must exist
(`firebase functions:secrets:set ZAP_NETWORK_HINT_SECRET`).
`DeviceService.currentNetworkHintHash` is an unrelated local cache key; never
use it for RTDB paths.
