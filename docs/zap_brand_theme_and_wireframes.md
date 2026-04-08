# Zap Brand Theme And Demo Wireframes

## Brand Core

- Positioning: direct file transfer with visible trust and fast action
- Visual metaphor: cyan signal ring + amber lightning bolt on a midnight field
- Demo goal: look sharp in dark-room demos without hiding the primary action

## Theme Tokens

| Token | Hex | Use |
| --- | --- | --- |
| Midnight | `#050814` | Primary background for launch surfaces |
| Signal Cyan | `#1FE4FF` | Primary action, focus states, active glow |
| Orbit Blue | `#2B7FFF` | Depth gradients, secondary emphasis |
| Bolt Amber | `#FFA528` | CTA energy, warnings, demo highlights |
| Frost Text | `#ECF8FF` | Headlines and high-contrast body copy |
| Muted Steel | `#9FB5D1` | Supporting copy and metadata |

## Typography

- Display: `Oxanium`
- UI and body: `Space Grotesk`
- Tone: precise, electric, confident, never generic SaaS-neutral

## Mobile Checkpoint

```text
MOBILE CHECKPOINT

Platform:     iOS + Android, with a static marketing site for desktop/mobile web
Framework:    Flutter app + static HTML/CSS launch site
Files Read:   app theme, auth shell, onboarding, privacy page, README, mobile-design refs

3 Principles I Will Apply:
1. Keep the primary action low, obvious, and thumb-reachable.
2. Use glow and motion to explain hierarchy, not to decorate empty space.
3. End key flows with visible proof: status, history, or confirmation.

Anti-Patterns I Will Avoid:
1. Tiny hero CTAs or top-corner-only critical actions.
2. Generic card grids with no product story.
```

## MFRI

- Platform Clarity: `5`
- Interaction Complexity: `2`
- Performance Risk: `2`
- Offline Dependence: `2`
- Accessibility Readiness: `4`

`MFRI = (5 + 4) - (2 + 2 + 2) = 3`

Interpretation: moderate risk. The direction is safe enough to implement, but demo validation still needs real-device checks for readability, one-hand reach, and contrast.

## Website Narrative

1. Hero: explain direct transfer and show the neon mark immediately.
2. Proof strip: remote, nearby, and recovery in one scan.
3. Product pillars: trust, speed, control.
4. Demo talk track: the sequence to present in a meeting.
5. Wireframes: three phone frames for discover, send, and history.
6. Theme system: palette and typography for website + app cohesion.
7. Privacy: legal detail without leaving the launch narrative.

## Launch Site Wireframe

```mermaid
flowchart TD
    A["Sticky Nav"] --> B["Hero: headline, CTA, logo art"]
    B --> C["Proof Strip"]
    C --> D["Feature Grid"]
    D --> E["Demo Talk Track"]
    E --> F["Phone Wireframes"]
    F --> G["Theme System"]
    G --> H["Privacy Policy"]
    H --> I["Footer"]
```

## App Wireframe Focus

### Home / Discover

```text
[Greeting + avatar]
[Primary route card]
[Remote | Nearby | Friends chips]
[Recent targets list]
[Bottom CTA: Start Transfer]
```

### Send Flow

```text
[Selected files summary]
[Target identity card]
[Transfer options]
[Bottom CTA: Send Securely]
```

### History / Proof

```text
[Transfer status summary]
[Recent activity list]
[Bottom CTA: Open Receipt / Reveal File]
```

## App Translation

- Default theme should feel best in dark mode for demos.
- Cyan remains the primary action color.
- Amber appears as a supporting highlight, not the base chrome.
- Rounded surfaces stay soft enough for touch, while typography and gradients carry the sharper personality.
