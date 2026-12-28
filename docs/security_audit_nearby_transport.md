# Nearby transport (LAN/hotspot): security model

Updated 2026-12-28 for the audit fixes (friend approvals, key checks, replay,
per-request MACs, sealed digest, presence names, LAN Direct in section 8).

Reviewed against the code on 2026-12-12 (v1.0.91+102). This replaces an earlier
audit that described a "nonce challenge" and a "visual and numeric safety
fingerprint". Neither exists. Everything below is what the code does.

Code lives in `lib/features/transfers/shared/services/networking/offline_nearby/`.
Do not change pairing, identity or encryption without reading this file and
`test/features/transfers/shared/services/networking/offline_nearby/offline_nearby_security_crypto_test.dart`.

## 1. What is implemented

**Identity.** Each install has one long-term X25519 key pair
(`offline_nearby_security_identity.dart`). The private key is in
`flutter_secure_storage`; the public key is in local preferences. A legacy
plaintext private key is migrated to secure storage on first use.

**Session keys.** For each request, both sides compute the static X25519 shared
secret of the two identity keys and derive 64 bytes with HKDF-SHA256, using the
request id as salt and `offline-nearby-secure-v2` as info
(`offline_nearby_security_crypto.dart`, `_createSecureSession`). The first 32
bytes are the AES-256-GCM key; the last 32 are an HMAC auth key. JSON bodies
and file chunks use a fresh random 12-byte nonce each, with the request context
or `transferId|chunkIndex|length|fileSize` as AAD. A remote key that
is not 32 bytes, or one that forces an all-zero shared secret (a low-order
point), is refused on both sides (`OfflineNearbyPairing`).

**Request authorization.** Resume, upload and cancel requests carry
`x-zap-auth` (HMAC of the request id, the same for the whole session) and
`x-zap-counter` + `x-zap-mac`, an HMAC over method, path, request id, transfer
id, chunk index, cancel actor and reason, and the counter. A sender announces
the MAC with `requestMac: true` inside its encrypted request, so it cannot be
stripped on the way; the receiver then requires it and takes each counter once.
Senders from before this announce nothing and are held to the token only.

**File hash.** The v3 stream ends with the SHA-256 as one more AES-GCM frame
(`x-zap-digest: sealed`) when the receiver's capabilities say `sealedDigest`.
Capabilities are not authenticated: an active attacker can remove the flag and
see the hash, and older receivers still get it in clear with an HMAC.

**Code verification between non-friends** (`offline_nearby_pairing.dart`,
commit-then-reveal):
1. The sender picks a random 16-byte nonce and sends only
   `SHA-256("zap-nearby-commit-v1|" + nonce)` inside the encrypted request. The
   receiver refuses a request without a commitment (`code-commitment-required`).
2. The receiver replies with its own random nonce.
3. The sender reveals its nonce at `POST /nearby/reveal`. The receiver checks it
   against the commitment, once per request.
4. Both sides show a 6-digit code: HMAC(authKey, `verify-v2:<requestId>` || 0 ||
   senderNonce || receiverNonce), first 4 bytes mod 1,000,000.
5. The sender confirms with an HMAC proof at `POST /nearby/confirm`. The
   receiver only answers once its user tapped "match" (`receiverReady`). If the
   receiver taps "don't match", the session is cancelled and the sender gets
   `verification-rejected` (`offline_nearby_server_confirm.dart`,
   `offline_nearby_security_dialogs.dart`).

The commitment means a man in the middle cannot try keys until both screens show
the same code, because both nonces are fixed before a code can be checked. The
code is only as strong as the users actually comparing it: 6 digits give a 1 in
1,000,000 chance of a coincidental match per attempt.

**Friend sessions** skip the code. The sender's cloud transfer session carries a
32-byte `lanSecret` that is mixed into the key material. The receiver reads
`transfer_sessions/{senderUid}/{sessionId}` from RTDB and checks sender and
recipient uid and device, `friends` mode, expiry and `pending` status
(`offline_nearby_friend_lan_auth.dart`). A uid claim without that secret is
only a claim and always gets the accept prompt, labelled "Not verified"
(`_autoAcceptsNearby` in `offline_nearby_receive.dart`).

**Files approved in a friend request** are saved without a second prompt only
when every offered file matches, by transfer id, size and save path (name plus
relative path), a file in the receiver's own copy of the accepted request
(`users/{uid}/transfer_requests/{requestId}`, whose files cannot change after
creation). Each approval works once and is remembered across restarts. Any
difference, a used approval or an unreadable record means the accept prompt; an
id the user did not pick is refused (`offline_nearby_friend_approval.dart`).

**Replay.** A request id is handled once: ids are remembered for 24 hours (the
longest life of a friend session), friend ones across restarts (saved before the request goes on), and a repeat
gets `duplicate-request` (`offline_nearby_request_guard.dart`).

**Presence** (`offline_nearby_discovery_presence.dart`, `..._socket.dart`).
Each device that is discoverable or reachable for its own devices and friends
broadcasts a JSON UDP datagram on port 41541 to
`255.255.255.255` and `<localNetworkPrefix>.255` every 2 seconds. It is
cleartext and unsigned and contains `uid`, `displayName`, `deviceId`, the
X25519 `publicKey`, the HTTP `port`, `expiresAt` and `visibility`
(`nearby`, `friend` or `own_device`).

**Transport.** The receiver runs a plain HTTP server bound to
`InternetAddress.anyIPv4` on an ephemeral port (`offline_nearby_server.dart`).
There is no TLS; confidentiality and integrity come from the AES-GCM layer
above. The server runs while the device is discoverable or advertises its own
devices, and closes when idle.

**Nearby Connections route** (Android radio, `nearby_native_*`, separate from
the LAN route above). Any endpoint can advertise any name, uid or device id and
has no key to prove them, so:
1. It only sends to a nearby peer the user tapped. Choosing a friend or an own
   device never picks it (`NearbyNativeTransferTransport`); that person's
   device is reached this way only through its nearby row. Pickers never hide a
   friend because of a peer, and nearby rows say "Not verified".
2. The link's authentication token from `ConnectionInfo` is the code. The
   sender's `offer` lists the files; the receiver's accept prompt and the
   sender's dialog show the same code. No file payload is sent before the
   sender confirmed and the receiver accepted
   (`nearby_native_transport_service_outgoing_offers.dart`,
   `..._incoming_offers.dart`). As on the LAN route, the file names in the offer
   reach the peer before the code is compared.
3. An approval covers exactly the listed files, once, on that connection, until
   the sender withdraws the offer. Files without one are asked about in a
   separate prompt (without a code).
4. Payloads nobody announces, refused ones and ones larger than announced are
   cancelled and deleted (`..._incoming_drop.dart`). Nearby itself stores bytes
   as they arrive, so a hostile sender can still use storage for a moment: at
   most 128 MiB unannounced and 2 GiB not yet accepted per device.
5. The public endpoint name holds a random tag per start and the display name,
   not the uid, device id or email.

Versions up to 1.0.95 do not know offers. They show no code and store the file
before asking; the sender is warned and has to choose "Send anyway". A hostile
device can pretend to be such a version, which is why the warning stays.

## 2. Known gaps

- **No forward secrecy.** Session keys derive from static long-term keys. An
  attacker who records traffic and later obtains a device's private key can
  decrypt it. Per-request ephemeral keys are not implemented.
- **Identity keys are not bound to accounts.** Presence is unauthenticated, and
  a peer's `publicKey` is whatever its datagram says. For non-friends the only
  defense against substitution is the 6-digit code comparison. Without a friend
  `lanSecret`, `senderUid` and `displayName` inside the request are unverified.
- **Presence is cleartext.** Anyone on the LAN can read uid, device id and
  public key, also when nearby visibility is off, and can forge datagrams. The
  display name is sent only while discoverable, and never taken from the email
  address. Hiding the uid needs a rotating id that older apps would not
  recognize.
- **File names go out before the code is compared.** The sender's list of names
  and sizes is encrypted to a key the code check has not confirmed yet. Hashes
  are no longer sent up front to non-friends. Closing the rest needs the code
  exchange before the file list, a protocol change.
- **An unverified uid can still raise a prompt.** Someone who claims a friend's
  or this account's uid gets as far as the accept prompt and the code.
- **Server reachable from every interface.** `anyIPv4` includes any VPN or
  tethering interface the OS exposes, not just the Wi-Fi/hotspot network.
- **Sender-authenticated key exchange** (pinning a peer's key after a first
  verified transfer) is deferred pending a crypto design review.

## 3. Hardening in place

| Threat | Control | File |
|---|---|---|
| Prompt flooding by an unauthenticated LAN peer | At most 3 pending prompts (2 per source IP), closed after a minute without an answer; 10 requests per minute per source IP, 30 per minute globally; extra requests get HTTP 429 `busy` | `offline_nearby_request_limiter.dart`, `_handleIncomingRequest` in `offline_nearby_server.dart` |
| Forged presence datagrams | Presence expiry capped to 2 minutes ahead (past or non-numeric values dropped), peer cache capped at 64 entries (oldest evicted), id/key/name lengths bounded, ports validated | `offline_nearby_presence_limits.dart` |
| Missed verification code | Receiver waits up to 4 seconds for another dialog to close, then shows the code on top | `offline_nearby_dialog_gate.dart` |
| Spoofed or hostile sender names | Control and bidi characters stripped, whitespace collapsed, 40 characters (64 for presence), plus a `(#xxxxx)` id suffix | `lib/features/transfers/shared/services/transfer/receive/sender_label.dart` |
| Silent acceptance of risky files | Never skips the prompt for executable-type extensions (apk, exe, msi, bat, ps1, js, sh, dmg and others), more than 50 files or more than 1 GiB | `lib/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart` |
| Auto-accept defaults | `quickAccept` defaults to `false`; auto-accept for friends needs per-friend trust (`trustedFriendIds`) | `receive_preferences_service.dart` |
| Impossible or colliding file lists | Negative or >16 TiB sizes and empty, long or repeated ids refused with `invalid-files` | `areNearbyOfferFilesValid` in `offline_nearby_request_guard.dart` |
| Name shown differs from name saved | The name is replaced by the last part of the save path when the request is parsed, before the prompt and the risky-file check | `_OfflineNearbyRequestFile.fromJson` |
| Hostile replies to a sender | Replies capped at 128 KiB, capabilities query limited to 5 seconds | `readNearbyReply` in `offline_nearby_request_payload.dart` |
| Oversized or slow request bodies | JSON size and content-type checks, 5-second body read timeout | `_readJsonRequest` in `offline_nearby_server.dart` |
| Probing request ids through cancel | Unknown id, empty transfer and bad token return the same response | `_handleCancelRequest` |
| Key-grinding for a matching code | Commit-then-reveal, one reveal per request | `offline_nearby_pairing.dart` |

## 4. Open items

- Per-request ephemeral X25519 keys (forward secrecy).
- Authenticated presence with a rotating id instead of the uid.
- Bind both public keys into the session keys or the code (new protocol
  version); today only low-order keys are ruled out.
- Compare codes before sending the file list.
- Bind the HTTP server to the active Wi-Fi/hotspot interface.
- Key pinning after a first verified transfer.

## 5. Verification

```sh
flutter test test/features/transfers/shared/services/networking/offline_nearby/
```

Relevant files: `offline_nearby_pairing_test.dart`, `offline_nearby_hardening_test.dart`,
`offline_nearby_security_crypto_test.dart`, `friend_lan_auth_test.dart`,
`offline_nearby_friend_approval_test.dart`, `offline_nearby_stream_test.dart`.

## 6. Local data at rest (no SQLCipher; decided 2026-11-05, reviewed 2026-12-12)

Status: **no-go for whole-database encryption for now.**

- Drift schema v7: `TransferHistoryTable` (`lib/shared/database/database.dart`),
  `FriendsTable` (`tables/friend_tables.dart`), `SystemNoticesTable`
  (`tables/notification_tables.dart`).
- Sensitive text columns are encrypted per field (AES-GCM, `enc:v1:` prefix):
  history `fileName`, `userOrDeviceName`, `filePath`
  (`lib/shared/services/system/history/history_service_crypto.dart`, which also
  re-encrypts legacy rows) and friends `friendEmail`, `friendDisplayName`
  (`lib/features/friends/services/friends/storage/friends_service_storage.dart`).
  Cipher: `lib/shared/services/system/storage/sensitive_data_cipher_service.dart`;
  the master key lives in `flutter_secure_storage`. Preferences use
  `encrypted_local_storage_service.dart`.
- Cached friend requests (names and emails) in GetStorage are encrypted with the
  same cipher (`friends_service_requests.dart`), and not cached without it.
  Plaintext lists from older builds are encrypted, or removed without secure
  storage, when the friends service first reads them.
- Still plaintext: history ids, sizes, timestamps, status, direction; friend
  uids and `isFavorite`; all `SystemNoticesTable` columns.
- Android sets `allowBackup=false` / `fullBackupContent=false`, so the DB is not
  in Google backups.
- Why not SQLCipher: a native lib on every platform, a plaintext-to-encrypted
  migration, key-loss risk that wipes user data, larger Windows/macOS builds.
- **Open:** notice titles/messages are unencrypted and may carry file or friend
  names. Encrypt those columns like history, or keep names out of notice text.
- Revisit if Drift stores message content/tokens/keys, a threat model or store
  review requires full at-rest encryption, or notice text is confirmed to carry
  file names and field encryption is rejected. Then use `sqlcipher_flutter_libs`
  with a random key in `SecureStorageService`, schema v8 with a one-time
  migration that never silently drops local-only history.

## 7. WebRTC transfer crypto follow-ups

Checked 2026-12-12 (v1.0.91+102) against `webrtc/transfer/webrtc_transfer_crypto*.dart`
and `webrtc_native_chunk_cipher.dart`.

**What ships.** Transfers between different accounts are encrypted above the
data channel, on top of DTLS/SCTP:
1. `crypto_init` / `crypto_ready` exchange raw X25519 public keys.
2. HKDF-SHA256 expands the shared secret to 64 bytes (`info`
   `webrtc-app-layer-secure-v1`, nonce = transfer id); the first 32 bytes are
   the AES key.
3. Each chunk is AES-256-GCM sealed as `[uint32 BE plainSize][16-byte tag][ciphertext]`,
   `aad = '<transferId>|<chunkIndex>|<plainSize>|<fileSize>'`, 12-byte nonce whose
   last 4 bytes are the big-endian chunk counter.
4. `createWebRTCChunkCipher` uses the Rust cipher (`native/zap_crypto` over
   `dart:ffi`, ~700-800 MB/s on x64) when bundled and the `disable_native_crypto`
   Remote Config flag is unset, else `WebRTCChunkCipherPool` (pure Dart isolate
   pool, ~22-35 MB/s). Frames are byte-identical across both. Windows
   (`windows/zap_crypto.cmake`), Android (`buildZapCrypto` in
   `android/app/build.gradle.kts`) and macOS (`scripts/macos_zap_crypto.py`) build
   the library when Rust is installed; release CI sets
   `ZAP_REQUIRE_NATIVE_CRYPTO=1`. iOS and web use the pool (an iOS static-link
   attempt is on branch `claude/ios-rust-crypto-wip`: symbols were not visible in
   the release binary).
5. The same library (`lib/shared/native/`) backs the offline nearby cipher and the
   streaming SHA-256 paths; the same flag sends all of it back to Dart. Worker
   isolates have no Firebase, so callers read the flag on the main isolate.

**Open: the key exchange is unauthenticated.** Nothing binds the X25519 keys to
the two accounts, so an attacker who can write to another user's signaling path
can complete both halves and read every chunk. DTLS still protects against
network attackers; today this layer is defence in depth against a compromised
relay, not end-to-end encryption against a compromised account server. Options:
sign the ephemeral key with a per-device long-term signing key plus
trust-on-first-use (best fit for the data model); mix a per-friendship secret
into the HKDF `info`; or show a short authentication string (strongest, adds a
step per transfer).

**Closed:** native AES vs. worker pool (`cryptography_flutter`) was resolved by
the Rust cipher, which works on any isolate; the pool stays as fallback.
Benchmark: `webrtc_chunk_cipher_benchmark_test.dart`.

**Invariants not to break.**
- Never reset the sender's chunk counter while its key is in use (nonce reuse
  leaks plaintext XOR and the auth subkey). `_ensureOutgoingAppLayerCrypto` only
  reuses the derived key while `outgoingChunkIndex == 0`, otherwise it runs a
  fresh handshake with a new ephemeral keypair.
- The nonce counter is capped at `_maxSafeNonceCounter` (well below 2^32); a
  transfer that would exceed it fails loudly.
- Chunk indexes are assigned synchronously in `_buildOutgoingBinaryChunk` and
  `_decodeIncomingBinaryChunk`; assigning after an `await` would reorder frames.
- Frames decrypt only in arrival order; anything buffering incoming frames must
  buffer them decrypted.

## 8. LAN Direct (own devices)

`lan_direct_transport_service*.dart`: the sender proves it can read the
receiver's `lanDirectKey` from the account's device record, then the stream is
encrypted (`lan_direct_secure_channel.dart`).

- The key is replaced on every hosting start and whenever a device disappears
  from the account's device list, then published again. Open connections end
  with the old key, transfers from the remaining devices included. A sender that still has
  the old key fails the handshake and falls back until the record reaches it.
- Sign-out (`stopHosting`) closes every accepted connection, not only the
  listener. After that, or after a key change, nothing already received on them
  is saved.
- Connections that have not proved the key: at most 32, and 8 per address.
