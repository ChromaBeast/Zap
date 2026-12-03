# Transfer Architecture Analysis & Optimization Report

> **Status check (2026-11-12).** Section 6 was originally written as a
> changelog and drifted from the code. It has been corrected against `lib/`:
> the transfer pipeline, LAN connection pool and `TransferStateManager` were
> removed as dead code, and cancellation now goes through `TransferCancelRouter`. Treat the rest of this
> report as historical analysis and verify against the code before acting on it.

## Executive Summary

This document provides a comprehensive analysis of the Zap file transfer architecture, identifying areas for improvement to achieve a native-like experience that surpasses Blip. The analysis covers performance bottlenecks, jank areas, cost optimizations, and architectural flaws.

---

## 1. Architecture Overview

### Transfer Routes (Priority Order)
1. **LAN Socket** (`LanDirectTransportService`) - Score: 100 - Direct TCP socket transfer
2. **Nearby Native** (`NearbyNativeTransportService`) - Score: 82 - Android Nearby Connections API
3. **Nearby Compat** (`LocalNearbyService`) - Score: 72 - Custom HTTP/UDP discovery + encrypted transfer
4. **WebRTC Remote** (`WebRTCManager`) - Score: 25 - Relay/peer-to-peer over internet

### Key Services
- `SmartTransferCoordinator` - Orchestrates route selection
- `AutoTransferOrchestrator` - Probes and ranks available transports
- `TransferRouteQualityCache` - Persists route success/failure history

---

## 2. Critical Issues & Jank Areas

> **Status check (2026-11-05):** the code samples below are from the original
> analysis and are historical. Verified against current code:
> - 2.1 fixed: `lib/shared/utils/transfer_checksum.dart` hashes files of 10MB
>   or more in a background isolate and reports progress.
> - 2.2 fixed for peers that advertise `deferredHashCap`: Nearby Native sends
>   the file at once and hashes it alongside (`_queueDigest` in
>   `nearby_native_transport_service_digest.dart`). Only legacy peers that
>   never send a hello still get the checksum up front.
> - 2.3 partly changed: RTDB progress writes are now throttled to 1500ms
>   (`_minTimeBetweenWritesMs` in `transfer_progress_helpers.dart`), not 500ms.
> - 2.4-2.8 not re-verified.

### 2.1 **CRITICAL: SHA256 Checksum Blocks Main Thread**

**Location:** `transfer_checksum.dart:27-31`

```dart
static Future<String?> sha256ForFilePath(String path) async {
  final file = File(path);
  if (!await file.exists()) return null;
  final digest = await sha256.bind(file.openRead()).first;
  return digest.toString();
}
```

**Problem:** 
- SHA256 calculation happens synchronously before transfer starts
- For large files (1GB+), this can take 10-30 seconds
- UI appears frozen during this calculation
- Called in `sendFilesToPeer` before any progress is shown

**Impact:** Users perceive the app as frozen when sending large files.

**Recommendation:**
- Calculate checksum in a separate isolate using `compute()`
- Show "Calculating integrity..." with a progress indicator
- Stream the file once for both checksum and transfer (read once, hash while sending)

**WebRTC route — done (2026-11-15): trailer digest.** Both peers advertise
`transferFeatures` (comma-separated string) in their offer/answer; a peer that
lists `trailerHash` gets metadata with `hashInEnd: true` and no `sha256`, and
the digest arrives in `end` (sealed with the transfer key under app-layer
encryption, context `end:<transferId>`). `sendData` takes `computeSha256`
instead of a pre-awaited digest:
- From offset 0 each source chunk feeds a `WebRTCIsolateIncrementalDigest` as it
  is read; the receiver's `_startIncomingDigest` now also starts on `hashInEnd`.
- On resume the stream covers only the tail, so the caller's full-file hash
  (usually already primed and cached) runs beside the send.
- If the streaming worker falls behind its 16 MB queue, the sender re-hashes
  the file before `end`: slower, never unverified.
- A missing, malformed or undecryptable trailer fails the file like a mismatch.
- Peers without the feature, and web senders (no isolates), keep the pre-hash
  in metadata. Remote-share batches skip priming the next file's hash when the
  peer takes trailers; friend share no longer awaits the hash before
  connecting. Files: `webrtc_transfer_sender_integrity.dart`,
  `webrtc_transfer_trailer.dart`.

---

### 2.2 **CRITICAL: Sequential File Processing in Batch Transfers**

**Location:** `nearby_native_transport_service.dart:188-236`

```dart
for (var index = 0; index < files.length; index += 1) {
  final file = files[index];
  // ... checksum calculation blocks
  // ... transfer blocks
}
```

**Problem:**
- Files are processed one at a time
- Each file requires: checksum → connection → transfer → confirmation
- No pipelining or parallel preparation

**Impact:** Batch transfers feel slow, especially with many small files.

**Recommendation:**
- Pipeline file preparation (calculate next file's checksum while current transfers)
- Use `Future.wait()` for independent operations
- Show aggregate progress for batch transfers

---

### 2.3 **HIGH: Progress Update Throttling Issues**

**Location:** `transfer_progress_helpers.dart:4-6`

```dart
static const double _writeThreshold = 0.01;
static const int _minTimeBetweenWritesMs = 500;
```

**Problem:**
- 500ms between RTDB writes is still aggressive for real-time sync
- Progress updates trigger notification refresh on every update
- No local UI throttling - every progress event rebuilds widgets

**Impact:** Battery drain, network overhead, potential UI jank from excessive rebuilds.

**Recommendation:**
- Increase RTDB throttle to 1000-2000ms
- Use local debouncing for UI updates (show smooth interpolated progress)
- Batch progress updates in memory before persisting

---

### 2.4 **HIGH: Discovery Timeout Too Short**

**Location:** `smart_transfer_coordinator.dart:144`, `nearby_native_transport_service.dart:144`

```dart
Duration timeout = const Duration(milliseconds: 1200)
```

**Problem:**
- 1.2 second timeout for peer discovery is aggressive
- Nearby Connections API can take 2-3 seconds for discovery
- Users may see "No route available" when peer is actually there

**Impact:** Failed transfers that would have succeeded with slightly longer wait.

**Recommendation:**
- Increase timeout to 2500-3000ms
- Show "Searching for device..." status during discovery
- Use cached peer info more aggressively

---

### 2.5 **HIGH: No Connection Pooling**

**Location:** `lan_direct_transport_service.dart:133-137`

```dart
final socket = await Socket.connect(
  host,
  port,
  timeout: const Duration(seconds: 4),
);
```

**Problem:**
- New socket connection created for each transfer batch
- No connection reuse between transfers
- TCP slow-start penalty on every transfer

**Impact:** First chunk of every transfer is slower than necessary.

**Recommendation:**
- Implement connection pooling with keep-alive
- Reuse existing connections for same device
- Pre-warm connections to frequently-used devices

---

### 2.6 **MEDIUM: Encryption Overhead in Nearby Compat**

**Location:** `offline_nearby_security_crypto.dart:140-157`

```dart
Future<_OfflineNearbyEncryptedPayload> _encryptBytes(
  _OfflineNearbySecureSession session,
  List<int> bytes, {
  required List<int> nonce,
  required String aad,
}) async {
  final box = await AesGcm.with256bits().encrypt(
    bytes,
    secretKey: session.encryptionKey,
    nonce: nonce,
    aad: utf8.encode(aad),
  );
  // ...
}
```

**Problem:**
- AES-GCM encryption happens on main isolate
- 128KB chunks encrypted one at a time
- No hardware acceleration utilization

**Impact:** CPU-bound encryption limits transfer speed to ~50-80 MB/s on mobile.

**Recommendation:**
- Move encryption to background isolate
- Consider using ChaCha20-Poly1305 (faster on ARM without AES hardware)
- Batch encrypt multiple chunks in single isolate call

---

### 2.7 **MEDIUM: HTTP Server Per-Chunk Acknowledgment**

**Location:** `offline_nearby_receive_upload.dart:106-112`

```dart
await tempFile.writeAsBytes(plainBytes, mode: FileMode.append, flush: true);
final writtenBytes = await tempFile.length();
_updateTransfer(transferId, ...);
```

**Problem:**
- Each chunk requires disk flush (`flush: true`)
- HTTP response sent after disk write completes
- Blocks next chunk until current is fully persisted

**Impact:** Transfer speed limited by disk I/O latency, not network speed.

**Recommendation:**
- Use buffered writes with periodic flush
- Acknowledge chunks before disk persistence
- Implement async disk writes with write-back caching

---

### 2.8 **MEDIUM: WebRTC Data Channel Buffer Management**

**Location:** `webrtc_transfer_sender.dart:147-151`

```dart
await _waitForBufferedAmountBelow(
  channel,
  highWaterMark: highWaterMark,
  lowWaterMark: lowWaterMark,
);
```

**Problem:**
- Blocks on every chunk when buffer is full
- No predictive pacing
- Tuning profiles may not match real network conditions

**Impact:** Unnecessary pauses during high-speed transfers.

**Recommendation:**
- Implement leaky-bucket pacing based on measured throughput
- Use dynamic buffer thresholds based on RTT
- Pre-queue chunks to avoid blocking

**Done (2026-11-15): adaptive window and streamed compression.**
- `WebRTCAdaptiveSendWindow` (`webrtc_adaptive_send_window.dart`) replaces the
  fixed high-water mark. Each blocking wait in
  `_waitForBufferedAmountBelow` reports bytes drained over elapsed time. The
  window targets 250 ms of the smoothed drain rate and moves at most ×2 or ½
  per sample. Low mark is high/4.
- Floors and ceilings per profile (`webrtc_transfer_sender_tuning.dart`): LAN
  4–15 MB, balanced 1–15 MB, relay 256 KB–8 MB. The start values are the old
  fixed marks, clamped. 15 MB stays under libwebrtc's 16 MiB send-queue limit.
  Receiver backpressure marks still derive from the start values.
  `send_progress` logs `highWaterMark` and `drainBytesPerSecond`.
- Streamed gzip (level 1) is negotiated as `gzipStream` (not advertised on
  web). It is used only for text, data, log and source types above 64 KB, and
  never on `lanOptimized` or a `localNetwork` route (`webRtcShouldCompress`).
  Metadata carries `streamCompression: gzip` with the original `size`.
  `compressed` stays false, because that legacy flag declares the compressed
  size up front, which a stream cannot know.
- The receiver inflates each frame before storing it
  (`webrtc_transfer_receiver_inflate.dart`), so byte counts, resume offsets,
  AAD `fileSize` and the incremental digest all stay in original-file bytes.
  `end` reports `wireBytes`, and finalization waits for it. Output past the
  declared size, or corrupt gzip, fails the receive.
- Deflate runs on a worker isolate (`gzipOnWorker` in
  `webrtc_gzip_worker.dart`) with at most four read chunks in flight, so it
  no longer competes with the send loop on the root isolate.
- Not measured: real SCTP throughput. Tests use a fake channel with a
  simulated drain rate.

### 2.9 Encrypted LAN fast path for friends (WebRTC, native)

A friend transfer on the same Wi-Fi used to stay on SCTP, because LAN Direct is
same-account and plaintext. Now a session that advertises `lanFastPath` and is
`lanOptimized` moves file bodies over a direct TCP socket, negotiated on the
already-keyed data channel. Files are under `webrtc/lan/`.

- Only cross-account (so already app-layer encrypted), native, uncompressed
  transfers of at least 4 MB are offered. The receiver, just before `accept`,
  binds a one-shot listener and sends `lan_upgrade_offer {id, host, port,
  token}` (32 random bytes). Peers without the feature flag never see an offer
  and run exactly as before.
- The sender dials within 1.5 s (private/link-local IPv4 hosts only). Each side
  proves it holds the token with an HMAC, so the token never crosses the plain
  socket; it is single use, a wrong proof is refused (3 strikes closes the
  listener) and the listener closes after one connection or 5 s.
- Socket key = HKDF-SHA256(transfer key, salt = token, info
  `webrtc-lan-fastpath-v1`), a separate key from the channel's. Frames are the
  same AES-GCM frames from `WebRTCChunkCipherPool` with the same AAD binding and
  the shared chunk counter, length-prefixed on the socket. Control messages
  (metadata, accept, end, cancel) stay on the channel. No trust is added beyond
  the WebRTC session; follow-up 1 in `webrtc-transfer-crypto-followups.md`
  (unauthenticated key exchange) is unchanged.
- Delivery: the receiver sends `lan_ack` every 8 frames; the sender keeps up to
  32 unacknowledged plaintext chunks. Before `end` the sender sends `lan_flush
  {n}` and waits for the matching ack, so `end` never overtakes socket data.
- Fallback: if the dial fails, nothing changes. If the socket drops or stalls
  (10 s without an ack) the receiver reports `lan_fallback {next}`, its first
  missing frame; the sender re-seals the unacknowledged chunks under the
  channel key from index `next` (never previously used under that key) and
  continues on the channel with the same source stream.
- Not measured on real hardware. Tests cover upgrade, wrong/reused token,
  connect-failure fallback, mid-file drop and an old peer.

---

## 3. Cost Optimizations (Read/Write Reduction)

### 3.1 **Firebase Database Writes**

**Current Behavior:**
- Progress writes every 500ms per transfer
- History writes on every state change
- Signaling messages written individually

**Optimizations:**
1. Batch progress updates: Write only every 2-3 seconds
2. Use local state for UI, sync to RTDB only on completion
3. Batch ICE candidates (already implemented, but can increase batch window)

### 3.2 **Local Storage Writes**

**Current Behavior:**
- `TransferRouteQualityCache` writes on every success/failure
- `LanDiscoveryService` writes endpoint cache on every discovery

**Optimizations:**
1. Batch cache updates with debounce
2. Use in-memory cache with periodic persistence
3. Skip writes when value unchanged

### 3.3 **File System Operations**

**Current Behavior:**
- Temp file created, then copied to final location
- SHA256 verification reads entire file again

**Optimizations:**
1. Use `rename()` instead of `copy()` when possible (already attempted)
2. Calculate SHA256 during transfer (streaming hash)
3. Skip verification for trusted same-account transfers

---

## 4. Architectural Flaws

### 4.1 **Multiple Active Transfer Lists**

**Problem:**
- `NearbyNativeTransportService.activeTransfers`
- `LanDirectTransportService.activeTransfers`
- `LocalNearbyService.activeTransfers`
- Each service maintains its own list

**Impact:**
- No unified view of all transfers
- Duplicated code for transfer management
- Difficult to implement global transfer queue

**Recommendation:**
Create a centralized transfer state store that all services report to.
(Cancellation alone is already routed by `TransferCancelRouter`; see Phase 3.)

### 4.2 **No Transfer Prioritization**

**Problem:**
- All transfers treated equally
- No way to prioritize certain files
- Large file blocks small files in batch

**Recommendation:**
Implement transfer queue with priority levels and concurrent transfers.

### 4.3 **Route Selection Happens Per-Batch, Not Per-File**

**Problem:**
- Route selected once for entire batch
- If route degrades mid-batch, no fallback
- No consideration for file size in route selection

**Recommendation:**
Evaluate route per-file for large files, allow mid-batch route switching.

### 4.4 **No Bandwidth Adaptation**

**Problem:**
- Fixed chunk sizes regardless of network conditions
- No congestion detection
- No adaptive bitrate

**Recommendation:**
Implement bandwidth estimation and adaptive chunk sizing.

### 4.5 **Recovery State Persists Indefinitely**

**Location:** `offline_nearby_recovery.dart`

**Problem:**
- Failed transfers stay in recovery forever
- No expiration on recovery jobs
- Can accumulate stale entries

**Recommendation:**
Add TTL to recovery jobs (24-48 hours), auto-cleanup.

---

## 5. Native-Like Experience Improvements

### 5.1 **Perceived Performance**

1. **Show immediate feedback** - Display "Preparing..." instantly when user selects files
2. **Smooth progress animation** - Use animated progress bar with interpolation
3. **Sound/haptic feedback** - Add completion sounds and haptics
4. **Background transfer indicator** - Show in notification shade and app badge

### 5.2 **Discovery Experience**

1. **Instant nearby detection** - Use cached peers for immediate display
2. **Visual proximity indicator** - Show signal strength or distance estimate
3. **One-tap send** - Skip confirmation for same-account devices

### 5.3 **Error Recovery**

1. **Automatic retry** - Retry failed transfers 2-3 times before showing error
2. **Seamless resume** - Resume interrupted transfers without user action
3. **Clear error messages** - Explain what went wrong and how to fix

---

## 6. Recommended Implementation Priority

### Phase 1 (Critical - Week 1) ✅ COMPLETED
1. ✅ Move SHA256 calculation to background isolate
   - Modified: `lib/shared/utils/transfer_checksum.dart`
   - Added isolate-based calculation for files > 10MB
   - Added progress callback support
   - Added fallback to main thread with progress

2. ✅ Implement progress UI debouncing
   - Modified: `lib/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart`
   - Increased RTDB write throttle from 500ms to 1500ms
   - Added separate UI update throttling (100ms)
   - Added `shouldUpdateUi()` and `recordUiUpdate()` methods

3. ✅ Increase discovery timeout to 2500ms
   - Modified: `lib/features/transfers/shared/services/nearby_native_transport_service.dart`
   - Modified: `lib/features/transfers/shared/services/networking/offline_nearby/offline_nearby_matching.dart`
   - Changed timeout from 1200ms/1500ms to 2500ms for all peer discovery

### Phase 2 (High - Week 2) — partly superseded
1. ✖ File preparation pipelining — `TransferPipeline`/`TransferFileQueue` were
   added, never wired in, and removed as dead code (commit `952a8f84`). The
   LAN sender no longer pre-hashes at all for protocol v2 receivers: it hashes
   on a worker isolate while sending (`StreamingFileDigest`,
   `lan_direct_transport_service_send_bytes.dart`) and sends the digest in a
   `file_trailer` frame after the bytes; the receiver hashes incoming bytes on
   its own worker isolate. The hello frame still says `version: 1` and offers
   `maxVersion: 2`, so v1 receivers keep working; for them the sender still
   pre-hashes file N+1 while sending file N (`checksumFutures`). Loopback,
   cold 1 GB file: first byte 5.8 s → 0.14 s, total 12.2 s → 7.3 s
   (`lan_direct_throughput_benchmark_test.dart`, run with `--run-skipped`).
   Protocol v3 adds bundles: runs of files up to 1 MB (≤ 64 files, ≤ 16 MB)
   go in one `bundle_offer` with one decision and one result frame instead of
   two round trips per file (`lan_direct_transport_service_send_bundle.dart`,
   `_receive_bundle.dart`). Large files are spread over up to three sockets;
   small files and bundles stay on the first one, because in parallel they
   ran ~4x slower per file on loopback (cause not yet identified). Loopback:
   3 × 300 MB 176 → 365 MB/s. Bundles cannot show their gain on loopback,
   where a round trip costs almost nothing.

2. ✖ LAN connection pooling — `LanConnectionPool` was added, never wired in,
   and removed (commit `8cacd25c`). A LAN batch already reuses one socket for
   every file in the batch.

3. ⏳ Optimize encryption to background isolate (deferred to Phase 4)

### Phase 3 (Medium - Week 3-4) — superseded
1. ⚠️ Centralized transfer state manager — superseded
   - `TransferStateManager` was added but never registered and no transport
     reported into it, so the notification Cancel action only dismissed the
     notification. It has been removed.
   - Cancellation is now routed by
     `lib/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart`:
     LAN Direct, WebRTC, nearby native and offline nearby each register a
     canceller (injected through their constructors by
     `AuthenticatedSessionBinding` and the background isolate), and
     `NotificationService` hands the Cancel action's `transferId` to it.
   - A unified transfer list/event stream (4.1) is still open; each transport
     keeps its own `activeTransfers`.

2. ⏳ Implement bandwidth adaptation (deferred)
3. ⏳ Add transfer prioritization (deferred)

### Phase 4 (Polish - Ongoing) ✅ COMPLETED
1. ✅ Add haptic/sound feedback
   - Created: `lib/features/transfers/shared/services/transfer/feedback/transfer_feedback_service.dart`
   - Added `TransferFeedbackService` with haptic feedback for all transfer events
   - Supports transfer start, completion, failure, cancellation
   - Peer discovery and connection feedback

2. ⏳ Implement background transfer service (deferred - requires platform-specific implementation)

3. ✅ Add transfer analytics
   - Updated: `lib/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart`
   - Added `start()`, `event()`, `end()` methods matching existing API
   - Added `TransferTelemetryEvent` and `AggregatedTelemetryMetrics`
   - Real-time event stream for monitoring

---

## 7. Comparison with Blip

### Advantages Over Blip
1. Multiple transport routes (LAN, Nearby, WebRTC)
2. Payload encryption on the nearby and WebRTC routes (WebRTC's key exchange
   is not yet authenticated to the accounts; see
   `webrtc-transfer-crypto-followups.md`). LAN Direct is same-account only and
   sends plaintext over TCP.
3. Automatic route selection
4. Resume on WebRTC and LAN Direct. LAN offers carry a `resumeKey` (SHA-1
   of the sender's path, relative path, size and mtime); the receiver keys
   the `.part` file by it, keeps it when an attempt drops (not on cancel or a
   checksum failure), and answers the next offer with its length as the
   offset. Partials older than 7 days are swept once per run. Older peers
   ignore the key and restart from zero. A LAN batch that has started and
   then loses its connection (socket error or read timeout) reconnects on its
   own up to 3 times (1 s, 3 s, 8 s: `retryDelays`), resending only the
   unfinished files on the same cards, so resumable files continue from the
   partial. A receiver's refusal, a failed checksum and a cancel are not
   retried. Known edge: a drop after the receiver saved a file but before
   its result arrived resends it, and the duplicate-name policy applies.

### Areas to Match/Exceed Blip
1. **Speed** - Blip uses unencrypted direct transfer; need to optimize encryption
2. **Simplicity** - Blip has one-tap send; need to streamline UX
3. **Reliability** - Blip rarely fails; need robust error handling
4. **Discovery** - Blip finds devices instantly; need better caching

---

## 8. Code Quality Observations

### Positive Patterns
- Clean separation of transport implementations
- Good use of extension methods for code organization

## 9. Measuring Nearby Connections strategies (two Android phones)

`NearbyNativeTransportService` ships with `P2P_CLUSTER`. `P2P_POINT_TO_POINT`
is designed for the highest-bandwidth link but allows one connection at a time,
and both phones must use the same strategy to discover each other, so it cannot
replace the default until it is measured. Release builds ignore the switch.

Throughput for either strategy is **unmeasured** until this is run.

**Build** (debug or profile only, same value on both phones):

```bash
flutter run --dart-define=ZAP_NEARBY_STRATEGY=point_to_point   # or cluster / star
```

**Procedure**

1. Turn Wi-Fi off on both phones (Bluetooth and location on) so Nearby cannot
   fall back to a shared access point; repeat once with both on the same Wi-Fi.
2. Use one large file (about 500 MB to 1 GB), the same file for every run.
3. Install the cluster build on both, send A to B, then B to A. Repeat 3 times.
4. Install the point-to-point build on both and repeat steps 3.
5. Filter logs with `adb logcat | grep NearbyNativeTransport`.

**Record** (per run): strategy, direction, file size, Wi-Fi on/off, distance,
phone models and Android versions, and from the log lines:
`connection ... connectMs=` (connect latency) and
`payload ... seconds=... MiB/s=...` (per-payload throughput). The plugin does
not expose Nearby's bandwidth or medium upgrade events, so the medium is
inferred: roughly 20+ MiB/s suggests a Wi-Fi Direct or hotspot upgrade, a few
MiB/s or less suggests Bluetooth. Also note failures, reconnects and whether
discovery resumed after a transfer (point-to-point pauses advertising and
discovery while linked and restarts them on disconnect).
