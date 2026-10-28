# Nearby network hint

Cloud "Nearby" lets non-friends start a transfer session when both devices are
on the same network. The proof of "same network" is the discovery bucket,
`discovery/{networkHintHash}` in RTDB.

## How the hint is derived

`functions/social_nudge/src/network_hint.ts`:

```
networkHintHash = HMAC-SHA256(ZAP_NETWORK_HINT_SECRET, "<publicScope>|<lanPrefix>")
```

- `publicScope` is the caller address the server sees: the last
  `X-Forwarded-For` hop (earlier hops are caller-supplied), as the full IPv4
  address or the IPv6 /64.
- `lanPrefix` is `users/{uid}/devices/{deviceId}/private/localNetworkPrefix`.
  It is client-written, so it only narrows the bucket.

Clients get their bucket from the `GetNetworkHint` callable
(`discovery_service_network_hint.dart`). `resolveTransferAuthorization`
recomputes the sender's hint from the request address, so a hint cannot be
precomputed or claimed from another network. The older unsalted
`sha256(lanPrefix)` was enumerable and spoofable from anywhere.

`DeviceService.currentNetworkHintHash` stays a local hash and is used only as a
local cache key (TURN preference, route cache). Do not use it for RTDB paths.

## Deployment

Set the secret before deploying functions:

```bash
firebase functions:secrets:set ZAP_NETWORK_HINT_SECRET
```

Rotating it invalidates every open discovery window. Windows reopen with the
new hint after the 5-minute client cache expires.

## Known limitation

Devices on one Wi-Fi that reach Google over different address families (one
IPv4, one IPv6) get different hints and do not see each other through cloud
Nearby. LAN discovery (`offline_nearby/`, NSD) is unaffected.
