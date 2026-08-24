> Superseded historical design doc; describes a pre-Zap architecture (GetX/iOS-era). Kept for history only.

# Zap Mobile Design Definition

This document applies the `mobile-design` skill to Zap as it exists today. It defines the mobile design direction for the current Flutter app rather than proposing a generic design system.

## Product Context

- Platform: iOS and Android
- Framework: Flutter with GetX
- Navigation: bottom navigation for core areas, stack-pushed screens for secondary flows, bottom sheets for action mode selection
- Offline: required for nearby sharing and graceful degradation elsewhere
- Devices: phone-first; tablet layouts are deferred until explicit product demand exists
- Audience: consumer and prosumer users who want fast, trusted file transfer with minimal setup

Evidence used:

- `pubspec.yaml`
- `README.md`
- `lib/main.dart`
- `lib/core/theme/app_theme.dart`
- `lib/features/main/screens/main_screen.dart`
- `lib/features/home/screens/home_screen.dart`
- `lib/features/home/widgets/sections/action_buttons_section.dart`
- `lib/features/home/widgets/sections/action_buttons_sheet.dart`
- `lib/features/friends/screens/friends_screen.dart`
- `lib/features/history/screens/history_screen.dart`
- `lib/features/transfer/screens/file_selection_screen.dart`

## MFRI

| Dimension | Score | Rationale |
| --- | --- | --- |
| Platform Clarity | 5 | Both `ios/` and `android/` are present and the app is already cross-platform |
| Interaction Complexity | 3 | Core navigation is simple, but transfer flows branch through sheets, permissions, QR, nearby, and recovery |
| Performance Risk | 3 | Active transfers, history, discovery, and device lists can become expensive on mobile |
| Offline Dependence | 1 | Nearby mode must work offline, but the entire app is not blocked on offline behavior |
| Accessibility Readiness | 3 | The app already uses explicit buttons and large cards, but no documented accessibility audit exists |

Estimated MFRI:

```text
(5 + 3) - (3 + 3 + 1) = 1
```

Interpretation: Risky. Keep flows simple, validate on-device, and avoid adding interaction complexity without a strong product reason.

## Mobile Checkpoint

```text
MOBILE CHECKPOINT

Platform:     iOS + Android
Framework:    Flutter + GetX
Files Read:   main.dart, app_theme.dart, main_screen.dart, home_screen.dart,
              action_buttons_section.dart, action_buttons_sheet.dart,
              friends_screen.dart, history_screen.dart,
              file_selection_screen.dart, README.md

3 Principles I Will Apply:
1. Keep send and receive actions obvious, reachable, and one-hand friendly.
2. Treat offline nearby as a first-class mode with explicit visibility, trust, and recovery states.
3. Favor low-cognitive-load flows that survive interruption, backgrounding, and network changes.

Anti-Patterns I Will Avoid:
1. Desktop-density layouts or multi-column structures on phone screens.
2. Hidden transfer states, gesture-only actions, and silent failure paths.
```

## Design North Star

Zap should feel like a trusted utility, not a social feed or a desktop dashboard compressed onto a phone. The UI should communicate three things immediately:

- what I can do right now
- whether this device is discoverable, connected, or waiting
- how to recover if a transfer or request does not complete

The home experience should optimize for a distracted user opening the app to send or receive in under 10 seconds.

## Information Architecture

### Root Navigation

- Keep the current three-tab shell: Home, Friends, History.
- Keep Profile as a pushed secondary screen from the Home header avatar.
- Do not introduce a drawer.
- Keep QR, file selection, add friend, and detailed settings as stack screens or sheets.

### Screen Roles

- Home: action hub for send, receive, nearby mode, active transfers, and available targets
- Friends: trusted-people layer for request-based transfer
- History: proof, recovery, and repeat-action surface
- Profile: account, devices, storage, logs, update state, and settings

## Visual System

### Brand Direction

Use the existing Zap palette and keep the visual tone clean, practical, and slightly bold:

- Primary action blue: `#135BEC`
- Supporting blue: `#5C87F2`
- Receive and success teal: `#00B8A9`
- Error red: `#E53935`
- Light surface: `#F7F8FD`
- Dark background: `#0F1117`

The visual language should continue using high-contrast action cards, rounded surfaces, and restrained shadow. Avoid adding ornamental gradients or glossy effects to core utility screens.

### Typography

- Keep Manrope as the brand typeface because it is already wired through `AppTheme`.
- Use strong weight for action labels and screen titles.
- Keep secondary copy short and plain.
- Avoid long paragraphs inside screens; use one-sentence helper text.

### Spacing And Shape

- Base spacing scale: 4, 8, 12, 16, 20, 24, 32
- Small radius: 12
- Standard card and input radius: 16
- Hero card and sheet radius: 24
- Minimum tappable height: 48 logical pixels
- Preferred primary control height: 52 to 56 logical pixels

## Core Interaction Rules

### Home

- Preserve the current top-to-bottom order: greeting, primary actions, discovery mode, state banner, active transfers, device targets.
- Keep Send and Receive as the largest elements on the screen.
- Ensure both primary cards remain above the fold on common phone heights.
- Treat active transfers as urgent state, not background decoration.

### Send And Receive Sheets

- Keep mode choice in bottom sheets because it matches the current architecture and reduces navigation depth.
- Each action row must explain destination and trust model, not just the transport.
- Show a short consequence statement for Nearby, QR, Friends, and My Devices.
- Do not add more than four primary send options without regrouping the UI.

### Friends

- Keep the two-tab structure for Friends and Requests.
- Preserve the floating add-friend CTA, but ensure the label stays visible and the button remains at least 56 high.
- Use friend presence and request state as the primary visual signal, not decorative badges.

### History

- Keep search immediately available.
- Treat history items as proof and recovery records: status, direction, peer, timestamp, size, and available next actions should be scannable without opening details.
- Put destructive "clear all" actions away from habitual search and navigation taps.

### File Selection

- Keep this as a full screen, not a sheet.
- Show selected count, total size, and any blocked files before the final transfer CTA.
- Ensure the bottom action area never obscures the last visible file row.

### Profile

- Keep settings in grouped, touch-safe tiles.
- Keep destructive actions, like logout or log deletion, visually separated from neutral settings.
- Show storage and update state as status cards, not buried text.

## State Design

Every major screen must define the following:

- Loading: visible skeleton or spinner plus short status copy
- Empty: explain what the user can do next
- Error: explain the cause in plain language
- Recovery: provide retry, alternate path, or dismissal
- Success: confirm with inline state and, when useful, local notification

### Transfer-Specific States

For send, receive, and recovery flows, always expose:

- preparing
- waiting for approval or peer
- transferring
- verifying
- completed
- failed
- retry available

Do not collapse all non-success states into a single generic loader.

## Offline, Trust, And Permission UX

- Nearby mode is a core product capability and must never feel hidden or experimental.
- When discoverable mode is enabled, show duration, network requirement, and whether the device is currently visible.
- Ask for camera, notifications, storage, and nearby-related permissions only at the point of need.
- If permission is denied, explain the fallback path in the same UI, not only through a toast.
- Security-sensitive flows should use verification copy that sounds concrete, not abstract. Example themes: same Wi-Fi, verification code, trusted device.

## Accessibility Rules

- All tappable controls must be at least 48 by 48.
- Do not rely on color alone for transfer status.
- Keep icon-only actions secondary unless the action is universally understood and also labeled elsewhere.
- Support larger text without clipping CTA labels or tab text.
- Use explicit semantics for progress, success, warning, and destructive actions.

## Platform Behavior

### Shared

- Keep business logic and transfer semantics unified across iOS and Android.
- Keep the three-tab shell and sheet-based option picking on both platforms.

### iOS

- Preserve edge-swipe back where possible.
- Favor lighter modal presentation and less visually heavy feedback.
- Avoid Android-style stacked action bars in detail screens.

### Android

- Respect system back behavior everywhere.
- Use Material bottom sheets and persistent inline status where appropriate.
- Assume broader device variance and test touch density carefully.

## Performance Guardrails

- Continue using slivers and lazy lists for dynamic sections.
- Keep live transfer progress updates narrow in scope so whole screens do not rebuild unnecessarily.
- Avoid adding heavy blur, large shadows, or always-on animation to screens with active progress.
- Treat history and device lists as performance-sensitive surfaces from the start.

## Implementation Priorities

1. Normalize minimum touch targets and spacing across segmented controls, icon buttons, and action rows.
2. Standardize transfer status language and recovery UI across nearby, QR, friends, and remote-device flows.
3. Strengthen permission-denial and offline-state messaging so the user always has a next step.
4. Validate the home screen, transfer sheets, and history search on real Android and iOS devices before any visual polish work.
