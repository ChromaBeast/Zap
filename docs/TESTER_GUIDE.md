# Zap tester guide

Released build: 1.0.91+102 (2026-12-12), Android closed testing and GitHub desktop release. Release status and owner steps: [`audit_2027_progress.md`](audit_2027_progress.md).

Zap sends files directly between devices: over the internet with friends
(WebRTC, encrypted), or offline over Wi-Fi/hotspot to nearby devices.
Main targets are Android and Windows. This build is a pre-release; expect rough edges.

## Install

| Platform | How |
|---|---|
| Android 9+ (alpha) | Request access at the Android alpha section of the Zap website, join the Google group `zap-alpha`, then opt in at <https://play.google.com/apps/testing/com.sheersh.zap> and install from Google Play. |
| Windows / macOS | Download the installer from the project's GitHub Releases page. The Windows installer is unsigned, so SmartScreen shows an unknown-publisher warning (choose More info, Run anyway). A firewall prompt may also appear: allow private networks so nearby transfers work. |
| Web | Browser build, see `docs/web_build.md`. Sign-in, friends and sharing work; nearby discovery and background transfers do not. |
| iOS | Not ready for testing (see limitations). |

## Account

1. Create an account with email, or sign in with Google.
2. Verify your email: open the link in the message, then return to the app.
3. Choose a unique username (your `@handle`). Friends find you by it.

## Test checklist

Note the result of each item (pass / fail / odd) in the feedback template below.

- [ ] **Sign-up, verify, handle:** new account, verification screen, username taken/free messages, sign out and back in.
- [ ] **Usage data opt-in:** Settings, Privacy & Discovery, "Help us improve the product" is off until you turn it on. Existing users see a one-time card on Home with Allow / Not now.
- [ ] **Receive prompts:** a file from a friend now asks before saving. Check Accept, Decline, and dismissing the prompt (the request should stay pending).
- [ ] **Risky-file warning:** send a file such as `.exe`, `.apk` or `.bat`. The receiver should get a warning and must confirm.
- [ ] **Friends:** send a friend request by username, accept it on the other device, remove and block a friend.
- [ ] **QR:** show your QR code, scan it from another device, share your QR link through the system share sheet, scan an invalid code (one error, no repeating toasts).
- [ ] **Nearby/LAN transfer:** two phones on the same Wi-Fi or hotspot. Pair using the verification code and confirm both phones show the same code before accepting. Send a photo and a larger file.
- [ ] **Large file:** send a file over 2 GB over the internet. You should get a notice about the limit. Try it nearby too.
- [ ] **Failure and resend:** turn off Wi-Fi mid-transfer, then use Resend / Send again. Check the message is understandable.
- [ ] **Progress:** progress bar and time remaining look sensible and do not jump around.
- [ ] **History:** open History, use Select, bulk delete several items. Expect one summary message that mentions any skipped items.
- [ ] **Accessibility:** turn on TalkBack (Android) or VoiceOver (iOS/macOS). Check the bottom navigation, transfer progress announcements, friend rows and the QR screen all have clear labels.
- [ ] **Language:** change the language in Settings (14 are available). Check no screen is cut off or still English.
- [ ] **Dark and light:** switch themes and check text contrast.

## Known limitations

| Area | Limitation |
|---|---|
| iOS | Not ready: no push notifications and no share extension. Nearby transfer on iOS is limited. |
| Android 15 | Background transfers use a data-sync foreground service, which Android limits to about 6 hours per day. |
| Internet transfers | Capped at 2 GiB per file. |
| Web | Receiving is capped at 128 MiB per file. |
| Windows | First run shows a firewall prompt; the firewall rule is only added if setup runs elevated. |
| Marketing video | The demo video has no captions. |

## Report a bug

In the app: Settings, Support & About, **Report an issue**. It opens an email to
`hello@sheershjaiswal.in` pre-filled with app version, platform and language.
Please add:

- App version and build (Settings, About), and device model with OS version.
- Steps to reproduce, what you expected and what happened.
- Screenshots or a screen recording.
- On Windows/macOS/Linux: the `logs` folder inside the app's support directory,
  which holds `zap-error.log` (the app keeps older copies as `zap-error.log.1`, `.2`, ...).
  On Windows this is under `%APPDATA%`; on macOS under `~/Library/Application Support`.

## Feedback template

```
Version / build:
Device and OS:
Connection (internet / nearby / both on same Wi-Fi):
Area (from the checklist):
Steps:
Expected:
Actual:
Attachments:
```
