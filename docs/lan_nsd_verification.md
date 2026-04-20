# Zap NSD LAN Verification Runbook

## Purpose

This runbook closes the final non-code validation step for Zap’s LAN routing work.

The implementation for NSD/mDNS-based LAN discovery is already in place. What remains is to verify, on real hardware and a real local network, that:

- Zap advertises `_zap._tcp` correctly
- peer devices discover and resolve the service correctly
- the smart router chooses the LAN socket route only when NSD resolution is live
- LAN transfer succeeds end-to-end
- stale or unavailable NSD resolution falls back to the next route correctly

This document defines the exact pass/fail criteria for that validation.

---

## Scope

This verification covers:

- `LanDiscoveryService`
- `LanDirectTransportService`
- `SmartTransferRoutePlanner`
- `SmartTransferCoordinator`
- route/runtime diagnostics shown in the app

This verification does **not** change code. It is a real-device QA and release-readiness checklist.

---

## Required Test Matrix

Run at minimum:

1. **Android → Android** on the same Wi‑Fi
2. **Android → Windows** on the same Wi‑Fi
3. **Same-account** device transfer on same Wi‑Fi
4. **Same-account** device transfer on different networks
5. **LAN unavailable / stale discovery** fallback case

Optional but recommended:

- router with AP/client isolation enabled
- hotspot network
- guest Wi‑Fi
- app cold-start on both devices
- sign-out/sign-in lifecycle verification
- Wi‑Fi switch while app is running

---

## Preconditions

Before running tests, ensure all of the following are true:

- both devices run a build that includes the NSD implementation
- both devices are signed into Zap with the **same account** for same-device routing tests
- the sender and receiver are on the same local network for LAN-positive tests
- local network permissions are granted where required
- firewall prompts are accepted on desktop platforms where applicable
- both apps are foregrounded for the first validation pass
- Zap has completed startup and device registration
- LAN hosting is expected to be active on the receiving device

Recommended environmental checks:

- both devices have working IP connectivity on the same subnet
- no VPN is active
- no enterprise network policy blocks multicast/mDNS
- Windows Defender Firewall is not blocking the app
- the router does not suppress peer-to-peer LAN traffic

---

## Expected LAN Routing Behavior

Zap should prefer LAN only when **all** of the following are true:

- target is a same-account device
- target is likely on the same local network
- target advertises LAN direct capability
- NSD discovery resolves a live endpoint for that exact device

If any of the above is false, Zap must fall past LAN to the next route according to platform policy.

Expected route order:

### Same-account device routes
- **Android:** `lan_socket -> nearby_native -> nearby_compat -> webrtc`
- **Windows:** `lan_socket -> webrtc`

### Friend routes
- **Android:** `nearby_native -> nearby_compat -> webrtc`
- **Windows:** `webrtc`

---

## Pass Criteria Summary

The NSD/LAN work is considered complete when all of the following pass:

1. the receiver advertises `_zap._tcp`
2. the sender resolves the receiver to a live host/IP and port
3. the planner selects `lan`
4. the actual transfer uses `lan_socket`
5. diagnostics show LAN route metadata correctly
6. disabling or breaking discovery causes correct fallback
7. sign-out or hosting stop removes advertisement/discovery eligibility correctly

---

## Test Case 1: Receiver advertises `_zap._tcp`

### Goal
Verify that the receiving device publishes one NSD service entry for Zap LAN transfer.

### Setup
- Device A and Device B on same Wi‑Fi
- same account on both devices
- Device B acts as receiver
- Device B is signed in and fully loaded

### Steps
1. Launch Zap on Device B.
2. Wait for normal initialization to complete.
3. Ensure the app is signed in.
4. Ensure LAN hosting is active.
5. Observe local-network diagnostics or platform discovery tools if available.

### Expected Result
A single Zap service is advertised with:

- service type: `_zap._tcp`
- service name: deterministic `Zap-...` style device name
- non-zero TCP port
- TXT/data fields containing:
  - `deviceId`
  - `ownerUid`
  - `version`
  - `display` or display-name-equivalent field

### Pass Criteria
- advertisement appears after sign-in / hosting start
- the service uses `_zap._tcp`
- the port is present and valid
- identity fields correspond to the signed-in receiver device

### Fail Examples
- no service appears
- wrong service type
- zero or missing port
- missing `deviceId` or `ownerUid`
- multiple duplicate service registrations for one device

---

## Test Case 2: Sender discovers and resolves receiver

### Goal
Verify that the sender discovers the receiver’s NSD service and resolves it to a usable endpoint.

### Setup
- continue from Test Case 1
- Device A is sender
- Device B is receiver

### Steps
1. Launch Zap on Device A.
2. Wait until the app finishes startup.
3. Keep both devices active on the same Wi‑Fi.
4. Open any diagnostics view that exposes LAN-discovered peers, if present.
5. Attempt to select Device B as a target from the normal UI.

### Expected Result
Device A resolves a LAN endpoint for Device B that includes:

- matching `ownerUid`
- matching `deviceId`
- host/IP
- TCP port
- recent discovery timestamp

### Pass Criteria
- Device A discovers Device B without manual IP entry
- the resolved endpoint maps to the correct `ownerUid + deviceId`
- the endpoint is fresh and usable
- the app can target Device B as a same-account device

### Fail Examples
- service is visible but never resolves to host/IP
- wrong device is matched
- stale endpoint remains after network changes
- endpoint exists but points to unusable host/port

---

## Test Case 3: Planner selects LAN for same-account same-Wi‑Fi device

### Goal
Verify that smart routing prefers LAN when NSD resolution exists and all LAN preconditions are satisfied.

### Setup
- Device A and Device B on same Wi‑Fi
- same account on both devices
- Device B discovered and resolved from Device A

### Steps
1. On Device A, choose Device B from `My Devices`.
2. Send a small test file.
3. Observe transfer diagnostics during setup and transfer.

### Expected Result
The planned route is LAN.

Expected metadata:

- chosen route: `lan`
- subtype: `lan_socket`
- fallback used: `false`
- same-account: `true`
- same-local-network: `true`

### Pass Criteria
- transfer is initiated over LAN
- the selected route is not nearby or WebRTC
- diagnostics identify LAN socket as the active route

### Fail Examples
- WebRTC used even though NSD resolution is live
- nearby route chosen first in a valid LAN case
- route metadata is missing or incorrect

---

## Test Case 4: End-to-end LAN transfer succeeds

### Goal
Verify actual file transfer over the LAN socket path.

### Setup
- continue from Test Case 3

### Steps
1. Send:
   - one small file
   - one medium file
   - optionally a multi-file batch
2. Let each transfer complete fully.
3. Open the received file(s) to confirm integrity.
4. Review diagnostics/history afterward.

### Expected Result
Each transfer completes successfully using LAN.

Expected diagnostics/runtime surface:
- route kind indicates LAN
- subtype indicates LAN socket
- setup latency is populated when available
- throughput is populated during transfer when available
- no fallback is reported for a healthy LAN path

### Pass Criteria
- receiver gets the file(s)
- file sizes match
- checksum/finalization behavior succeeds
- route remains LAN throughout
- no mid-transfer reroute occurs

### Fail Examples
- transfer begins on LAN and silently switches routes
- transfer stalls despite resolved endpoint
- receive completes with corrupted content
- route metadata contradicts actual path

---

## Test Case 5: LAN does not trigger without live NSD resolution

### Goal
Verify that LAN is not chosen solely from private-node compatibility fields when NSD resolution is absent.

### Setup
Use one of these:
- different networks
- discovery disabled
- receiver app closed or signed out
- network conditions that prevent NSD resolution

### Steps
1. Ensure the sender no longer has a live resolved LAN endpoint for the receiver.
2. Attempt the same send flow again.

### Expected Result
Zap does **not** choose LAN.

Expected behavior:
- Android same-account device: falls to `nearby_native`, then `nearby_compat`, then `webrtc`
- Windows same-account device: falls to `webrtc`

### Pass Criteria
- LAN is skipped when resolution is unavailable
- next route is selected deterministically
- fallback metadata is consistent with the selected path

### Fail Examples
- planner still chooses LAN using stale endpoint data
- send attempt targets dead host/port repeatedly
- route selection becomes nondeterministic

---

## Test Case 6: Pre-transfer fallback works correctly

### Goal
Verify route fallback before payload transfer begins.

### Setup
- same-account device pair
- arrange for LAN connection setup to fail before first payload
- examples:
  - receiver closes hosting socket
  - firewall blocks connection
  - endpoint becomes stale after discovery

### Steps
1. Start a send from Device A to Device B.
2. Cause or retain a setup-stage failure before payload is transferred.
3. Observe the route the app chooses next.

### Expected Result
Zap falls to the next route allowed by platform policy.

### Pass Criteria
- failure occurs before payload begins
- fallback route is attempted
- diagnostics indicate fallback usage
- transfer either succeeds on fallback or fails clearly with correct reason

### Fail Examples
- no fallback attempted despite setup-stage failure
- fallback metadata missing
- app loops on dead LAN endpoint without progressing

---

## Test Case 7: Mid-transfer failure does not reroute

### Goal
Verify that once payload transfer has started, Zap fails in place rather than rerouting.

### Setup
- establish a healthy LAN transfer
- interrupt the connection after payload bytes are already moving

### Steps
1. Start a larger transfer over LAN.
2. After progress advances, disable Wi‑Fi on one device or otherwise sever the LAN path.
3. Watch transfer behavior to termination.

### Expected Result
The transfer fails in place.

### Pass Criteria
- no mid-stream reroute occurs
- transfer ends with a clear failure state
- user can retry manually afterward

### Fail Examples
- app silently switches to another transport mid-transfer
- history/diagnostics imply a different route than was actually used

---

## Test Case 8: Advertisement stops on sign-out or hosting stop

### Goal
Verify lifecycle cleanup for NSD advertisement.

### Setup
- Device B is advertising successfully

### Steps
1. Sign out on Device B, or otherwise stop LAN hosting.
2. Wait for discovery state to settle.
3. Observe Device A’s discovery state.

### Expected Result
- Device B stops advertising
- Device A no longer resolves the old endpoint after refresh/expiry

### Pass Criteria
- advertisement disappears after sign-out or hosting stop
- stale endpoint does not remain indefinitely
- LAN route is no longer selected for Device B

### Fail Examples
- service remains discoverable after sign-out
- stale endpoint still drives LAN routing
- app requires restart to clear invalid state

---

## Test Case 9: Re-advertisement after sign-in or relaunch

### Goal
Verify that the service comes back correctly after lifecycle restart.

### Setup
- Device B previously stopped advertising

### Steps
1. Relaunch the app or sign back in on Device B.
2. Wait for initialization.
3. Observe Device A discovery state again.
4. Repeat a small file send.

### Expected Result
- Device B reappears as a resolved endpoint
- LAN route becomes eligible again
- transfer succeeds over LAN

### Pass Criteria
- advertisement resumes cleanly
- no duplicate ghost endpoints remain
- route planner returns to LAN behavior automatically

---

## Observability Expectations

During successful LAN transfer, verify as much of the following as the app exposes:

- chosen route
- connection subtype
- whether fallback was used
- fallback chain / plan
- setup latency
- average throughput
- final completion state

Expected LAN labels:
- route kind: `lan`
- subtype: `lan_socket`

Expected non-LAN fallback examples:
- `nearby_native`
- `nearby_compat`
- `webrtc_direct`
- `webrtc_relay`

---

## Recommended Test Files

Use these for consistency:

### Small
- 100 KB text or image file

### Medium
- 5 MB image/video/document

### Large
- 100 MB+ file

### Batch
- 5–20 mixed files with nested relative paths if supported

---

## Evidence to Capture

For each test case, capture:

- sender platform and version
- receiver platform and version
- network type and SSID
- account relationship
- selected target
- observed route
- observed subtype
- fallback used or not
- success/failure result
- screenshots of diagnostics if possible
- logs if available

Recommended evidence naming:
- `tc01_advertise_android_android.png`
- `tc03_planner_selected_lan.png`
- `tc06_pretransfer_fallback_webrtc.png`

---

## QA Result Template

Use this per test:

### Test ID
`TC-XX`

### Scenario
Short description

### Devices
- Sender:
- Receiver:

### Network
- SSID:
- same subnet: yes/no

### Preconditions
- signed in: yes/no
- same account: yes/no
- receiver advertising: yes/no
- sender resolved endpoint: yes/no

### Expected
Short expected outcome

### Actual
Short actual outcome

### Route Metadata
- route:
- subtype:
- fallback used:
- setup latency:
- throughput:

### Result
- PASS / FAIL

### Notes
Extra observations

---

## Release Readiness Decision

The NSD/mDNS LAN path can be called **complete** when:

- all required positive-path tests pass
- all required fallback-path tests pass
- lifecycle cleanup is verified
- at least one Android-to-Android and one Android-to-Windows same-LAN pass is recorded
- diagnostics are consistent with observed transport behavior

If any of the above fails, LAN should remain considered **implemented but not fully validated**.

---

## Final Sign-off Checklist

- [ ] `_zap._tcp` advertises from signed-in receiving device
- [ ] sender discovers the service
- [ ] sender resolves correct host/IP and port
- [ ] planner chooses LAN only when resolution is live
- [ ] LAN file transfer succeeds end-to-end
- [ ] diagnostics show `lan` + `lan_socket`
- [ ] no false-positive LAN routing when NSD resolution is absent
- [ ] setup-stage failures fall back correctly
- [ ] mid-transfer failures do not reroute
- [ ] sign-out / hosting stop removes advertisement
- [ ] relaunch or sign-in restores advertisement and routing eligibility

Once every box above is checked, the final remaining NSD verification work is complete.