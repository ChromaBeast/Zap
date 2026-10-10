# Sharing improvements — October 2026

## Stage 1: input alignment

AuthTextField and AppTextField center decoration children against single-line
editable text; AppSearchBar explicitly centers editable text. Username setup and
change-username share HandleAvailabilityField. Labels and error messages remain
outside the alignment calculation. Geometry tests cover focus, filled/error
states, light/dark themes, Hindi, disabled fields and 2× text.

## Stage 2: background behavior

Windows uses native notification-area APIs through an injectable desktop service.
Closing defaults to hiding in the tray; Settings offers Quit instead, optional
startup, and optional Explorer registration. Tray actions open Zap/settings or
request quit. Active quit confirms interruption and flushes recovery/history.
Single-instance launches forward arguments, Explorer recreation restores the icon,
and saved bounds are clamped to a connected display. Tray failure keeps the window
reachable. Android transfer protection uses identity leases across transports;
terminal/cancelled transfers release their own protection. Native service timeout
and startup failure interrupt transports while retaining their recovery records.
Android remains subject to platform foreground-service limits.

## Stage 3: Explorer intake

The per-user SendTo shortcut invokes `--send` with files/folders. No administrator
access or shell extension is needed. `--tray` supports optional Windows startup.
Launch requests queue before Dart workflow attachment. Valid entries retain folder
relative paths; invalid entries are reported. Existing drafts require confirmation
before replacement, and sending requires recipient selection.

## Stage 4: text/link content

The explicit composer and clipboard suggestion use the current recipient workflow.
UTF-8 content is limited to 64 KiB and stored in unique managed `.txt` sources.
Optional `contentKind` travels through transport metadata, recovery and encrypted
history metadata. Missing/unknown metadata remains ordinary file behavior; old
peers receive readable text files. Receivers can explicitly copy content or open
valid HTTP/HTTPS links. Content bodies do not enter signaling or notifications.
Recovery retains sources, and history cleanup checks other references first.

## Stage 5: localization and controls

English remains the default; Hindi selection persists across restarts and unknown
saved locales fall back to English. ARB catalogs own app copy; Flutter generates
localization classes and the catalog lookup generator supplies AppCopy access.
Main Hindi controls were reviewed after machine-assisted translation. Filenames,
usernames, transport identifiers and diagnostic logs remain data. Native tray and
foreground-service labels receive the saved locale. Automatic routing is the
normal experience; per-send overrides are disclosed under Connection options,
and forced routing/STUN/TURN remain under Advanced connection settings. Friends,
nudges, compact statistics and existing capabilities remain available.

## Validation boundaries

Focused automated coverage lives in `test/shared/sharing_improvements_test.dart`
and `test/features/auth/widgets/auth_text_field_alignment_test.dart`, alongside
existing username and recipient-picker tests. Physical Android Home/screen-lock
and two-device transport round trips require connected devices. Native visual
tray/Explorer smoke checks and a native-speaker Hindi review remain release QA.
See the delivery message for build and complete-suite results.
