# WebRTC transfer crypto — follow-ups

Decisions and known gaps in the app-layer encryption on the WebRTC data channel.
Everything here is deliberate and deferred, not forgotten.

## What ships today

Every transfer between two different accounts is encrypted above the data
channel, on top of DTLS/SCTP:

1. `crypto_init` / `crypto_ready` exchange raw X25519 public keys over the data
   channel.
2. HKDF-SHA256 expands the shared secret to 64 bytes, `info` =
   `webrtc-app-layer-secure-v1`, `nonce` = the transfer id. The first 32 bytes
   are the AES key; the rest is reserved.
3. Each chunk is AES-256-GCM sealed into
   `[uint32 BE plainSize][16-byte tag][ciphertext]`, with
   `aad = '<transferId>|<chunkIndex>|<plainSize>|<fileSize>'` and a 12-byte nonce
   whose last 4 bytes are the big-endian chunk counter.
4. `createWebRTCChunkCipher` picks the implementation per derived key:
   `WebRTCNativeChunkCipher` (Rust `native/zap_crypto`, hardware AES-GCM over
   `dart:ffi`, ~700-800 MB/s on x64) when its library is bundled and the
   `disable_native_crypto` Remote Config flag is not set, otherwise
   `WebRTCChunkCipherPool` (pure Dart on a small isolate pool, ~22-35 MB/s).
   Frames are byte-identical, so peers on either implementation interoperate.
   Windows (`windows/zap_crypto.cmake`), Android (`buildZapCrypto` in
   `android/app/build.gradle.kts`) and macOS (`scripts/macos_zap_crypto.py`,
   a universal `libzap_crypto.dylib` embedded in `Zap.app/Contents/Frameworks`)
   build the library when Rust is installed; release CI sets
   `ZAP_REQUIRE_NATIVE_CRYPTO=1` so it cannot ship without it. iOS links a
   static library into the Runner binary (`scripts/ios_zap_crypto.py`, run by
   the "Build zap_crypto" phase, `-force_load`, non-global strip style) and
   loads it with `DynamicLibrary.process()`. Web uses the pool (it never
   imports `dart:ffi`).
5. The same library (`lib/shared/native/`) also backs the offline nearby
   cipher (`createOfflineNearbyCipher`, ~39× the Dart pool, which re-expanded
   the key per chunk) and the streaming transfer SHA-256 paths
   (`startSha256Conversion`, `NativeSha256`: the WebRTC incremental digest,
   the LAN-direct `StreamingFileDigest`, the file-checksum isolate, progress-
   reporting and stream checksums, and the nearby upload hash; ~18×
   `package:crypto`). Still pure Dart: small files hashed without a progress
   callback (`TransferChecksum._calculateFileHash`, below the 10 MB isolate
   threshold), in-memory `sha256ForBytes` / `sha256ForFilePathSync`, and every
   HMAC; all are small inputs. One Remote Config flag,
   `disable_native_crypto`, sends all of it back to Dart. Worker isolates have
   no Firebase, so callers read the flag on the main isolate and pass it in.

## Follow-up 1 — the key exchange is unauthenticated

The X25519 public keys are exchanged over the data channel with nothing binding
them to the two accounts involved. The channel itself is reached through
Firebase-mediated signaling, so an attacker who can write to another user's
signaling path can complete both halves of the exchange and read every chunk.

This is not a regression and it is not what the layer is currently for: DTLS
already protects the bytes against a network attacker, and this layer's practical
value is that plaintext never sits in the relay's memory. Closing the gap needs
one of:

- **Sign the ephemeral key.** Each device already has a stable identity in the
  backend. Publish a long-term signing key per device, sign the ephemeral X25519
  public key with it, and verify against the friend record before deriving. Also
  requires a trust-on-first-use record so a swapped identity key is visible.
- **Bind to a value only the two accounts share.** Mix a per-friendship secret
  into the HKDF `info`, so a substituted key derives a different transfer key and
  the first chunk fails to authenticate.
- **Short authentication string.** Show both users a few digits derived from the
  handshake transcript to compare out of band. Strongest, but it puts a step in
  front of every transfer.

The first option is the one that fits the existing data model. Until one lands,
the honest description of this layer is "defence in depth against a compromised
relay", not "end-to-end encrypted against a compromised account server".

## Follow-up 2 — native AES and the worker pool are mutually exclusive

> Resolved differently: the Rust cipher above is called over `dart:ffi`, which
> works on any isolate, so no platform channel is involved and the pool stays as
> the fallback. The notes below describe the `cryptography_flutter` option that
> was not taken.

`cryptography_flutter` replaces the pure-Dart AES-GCM with the platform's
implementation (`javax.crypto` / CryptoKit), which is roughly an order of
magnitude faster than `package:cryptography`'s Dart GHASH.

It dispatches over a platform channel, and platform channels are only available
on the root isolate. So it cannot be called from
`WebRTCChunkCipherPool`'s workers: **adopting it means deleting the pool**, not
layering the two. The replacement shape is the pool's interface
(`WebRTCChunkCipher`) implemented against the plugin on the root isolate, with
the in-flight window in the sender doing the pipelining instead of the workers.

If you take this on:

- Keep `WebRTCChunkCipherPool` as the fallback. The plugin does not cover every
  platform, and it falls back to the Dart implementation when it cannot use the
  native one — on the root isolate, where that is the worst place for it.
- Measure first, with
  `test/features/transfers/shared/services/networking/webrtc/webrtc_chunk_cipher_benchmark_test.dart`.
  It reports MB/s for the pool and for the per-chunk `Isolate.run` shape it
  replaced; add a third case for the plugin before switching anything.
- Re-check the copies. The pool's workers do their own framing so the ciphertext
  is never copied out of the frame. A root-isolate implementation has no port
  copies to avoid but also no free parallelism.

## Invariants worth not breaking

- **The sender's chunk counter must never be reset while its key is still in
  use.** Nonce = counter, so reusing a (key, nonce) pair with AES-GCM leaks the
  XOR of the two plaintexts and, worse, the authentication subkey. The retry path
  in `_ensureOutgoingAppLayerCrypto` therefore only reuses the derived key while
  `outgoingChunkIndex == 0`, and otherwise discards it and runs a fresh
  handshake. The ephemeral keypair is regenerated per handshake, so the new key
  differs.
- **The nonce counter is capped** at `_maxSafeNonceCounter`, well below 2^32, so
  the counter cannot wrap into a reused nonce. A transfer that would exceed it
  fails loudly instead.
- **The chunk index is assigned synchronously** in both
  `_buildOutgoingBinaryChunk` and `_decodeIncomingBinaryChunk`. That is what lets
  several chunks be in flight through the pool at once while frames stay in
  order; making either of those assignments happen after an `await` would
  silently reorder frames.
- **Frames are only decryptable in arrival order**, because the nonce is the
  arrival counter. Anything that buffers incoming frames has to buffer them
  *decrypted* — buffering raw frames and replaying them later writes ciphertext
  to the file.
