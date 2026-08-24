# Transfer Route UX Spec — "Best of both worlds"

Status: partial-implemented (see §4) · Author: session notes 2026-08-24 ·
Companion: `docs/lan_nsd_verification.md`, `docs/ux_and_cross_platform_findings.md`

## 1. Goal

Users get LAN speed automatically when the target is on the same network and
WebRTC reliability otherwise — and can always SEE which path was used and WHY a
fallback happened. No manual transport selection in the default flow.

## 2. Current architecture (verified anchors)

- **Selection engine**: `AutoTransferOrchestrator.send`
  (`auto_transfer_orchestrator.dart:41-170`) probes registered transports in
  parallel (~1.8 s cap), ranks by static score (lan_socket 100 > nearby_native
  82 > compat 72 > webrtc 25) adjusted by `TransferRouteQualityCache`
  (±per-route history, 10-min TTL), then attempts sequentially — first success
  wins; failures fall through to the next rank. That fall-through IS the
  LAN→WebRTC fallback (`:104-151`).
- **Fast path**: `SmartTransferCoordinator.sendToDevice` tries a cached LAN
  endpoint before auto-routing (`smart_transfer_coordinator.dart:96-137`).
- **Detection**: `DeviceService.isLikelySameLocalNetwork` +
  `currentNetworkHintHash`; cache keys are network-scoped.
- **Receive side**: passive everywhere (send-path picks routes only).
- **Known asymmetry**: Windows hosts/sends LAN TCP but receives via WebRTC
  (route policy, `docs/lan_nsd_verification.md:88-96`). Route choice must
  respect receiver capability, not just sender preference.

## 3. Design

### 3.1 Settings model (FOLLOW-UP — not implemented yet)

`RoutePreference { automatic, preferDirect, internetOnly }`, stored beside
receive preferences. Semantics:

| Value | Orchestrator behaviour |
|---|---|
| automatic (default) | exactly today's scoring |
| preferDirect | direct transports get +25 score bump; if all direct attempts fail, still falls through to internet |
| internetOnly | direct transports unregistered for the job |

Hook point: `_buildTransports()` / probe ranking input
(`smart_transfer_coordinator_extension.dart:73-93`, orchestrator `:86-100`).
Surface: Transfers settings card, one `AppToggle`-style selector.

### 3.2 Transparency layer (IMPLEMENTED this cycle)

1. **Typed route on the live row** — `ActiveTransfer.routeLabel`
   (`active_transfer.dart`) set explicitly by transport producers; progress-row
   subtitle prefers the field, legacy `'Route:'` substring heuristic kept as
   fallback (`transfer_progress_item_content_labels.dart:25-41`).
   Labels: `LAN Direct`, `Nearby`, `Internet · Relay`, `Internet · Direct`.
2. **Pre-send badge** — `PickerTarget.directReady` computed in
   `device_picker_section.dart` for own devices (`lanDirectEnabled` +
   `isLikelySameLocalNetwork`) and nearby peers (same-LAN by definition);
   rendered as a small `Direct · faster` pill on the target circle
   (`device_picker_card.dart`).
3. **Fallback signal** — when an orchestrated send needed its second-ranked
   transport, one info toast: "Wi-Fi direct unavailable — sent over internet".
   Keyed off the orchestrator decision (attempt count + selectedTransportId),
   emitted once per send from the coordinator boundary using `AppToast.info`.
4. **Host-failure honesty** — `LanDirectTransportService.startHosting` failure
   no longer dies in Zap.log: emits a one-shot system notice ("This device
   couldn't enable direct Wi-Fi receiving") so users know why peers don't see
   them as direct targets.

### 3.3 Explicit non-goals (this cycle)

Manual per-transfer transport picker (rejected: decision burden); receive-side
route negotiation; discovery unification between nearby-presence and
friend-device lists (both listed in findings doc as follow-ups).

## 4. Implementation status

| Item | Status | Files |
|---|---|---|
| Typed routeLabel end-to-end | done | active_transfer.dart, progress labels, lan_direct/nearby/webrtc producers |
| Pre-send Direct badge | done | device_picker_section/card |
| Fallback toast | done | smart_transfer_coordinator.dart |
| Host-failure system notice | done | lan_direct_transport_service.dart |
| RoutePreference setting | follow-up | orchestrator hook point documented above |
| Discovery unification | follow-up | — |

## 5. Test plan

- Same-Wi-Fi phone→PC: badge shows pre-send; row shows `LAN Direct`; kill the
  LAN server mid-attempt → fallback toast fires, transfer completes over
  WebRTC row label `Internet · …`.
- Remote friend: no badge, `Internet ·` labels, no spurious toasts.
- Bind-port conflict on desktop (host another app on 41540-range): notice
  appears once, not per reconnect.
- Orchestrator unit tests still green (no scoring semantics changed).
