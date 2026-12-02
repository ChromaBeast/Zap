/**
 * Release notes shown on /changelog, newest first.
 *
 * Source: the Play Store notes in
 * android/fastlane/metadata/android/en-US/changelogs/<build>.txt, where
 * <build> is the number after "+" in pubspec.yaml's version. Add an entry
 * here when you add a new changelog file. Dates are the version-bump dates.
 * `desktop` marks versions with Windows/macOS downloads on GitHub Releases.
 */
export type ChangelogEntry = {
  version: string;
  date: string; // YYYY-MM-DD
  desktop?: boolean;
  notes: string[];
};

export const changelog: ChangelogEntry[] = [
  {
    version: "1.0.85",
    date: "2026-12-02",
    desktop: true,
    notes: [
      "Clearer connection picker: the selected Auto, Nearby or Internet option now stands out, with a smooth slide between choices.",
    ],
  },
  {
    version: "1.0.84",
    date: "2026-12-02",
    desktop: true,
    notes: [
      "Faster nearby sends: files start sending right away instead of waiting for a full integrity check first, and still arrive verified.",
      "Faster link and offline nearby transfers, with less extra disk reading on both ends.",
      "History opens and searches faster on devices with lots of transfers.",
      "Photo previews use far less memory and swipe more smoothly.",
      "Thumbnails for images you pick to send, and better battery life on the home screen.",
    ],
  },
  {
    version: "1.0.83",
    date: "2026-12-02",
    desktop: true,
    notes: [
      "Fixed nearby sends sometimes delivering the same files twice, including after a retry or app restart.",
      "Cancelling a nearby send to a friend now shows as cancelled, not failed, and files that already arrived are kept.",
      "Cleaner home screen: a simpler top bar with notifications and a profile menu, and a shorter recent activity list.",
      "More consistent colors across the app, including dark and super-dark themes.",
    ],
  },
  {
    version: "1.0.82",
    date: "2026-12-01",
    desktop: true,
    notes: [
      "Smaller download: about 5 MB less to install, from slimmer fonts and images.",
      "Profile avatars and the Zap logo load from lighter files and look the same.",
    ],
  },
  {
    version: "1.0.81",
    date: "2026-12-01",
    desktop: true,
    notes: [
      "Faster transfers on Android and Windows: encryption and file checks now run in native code, so nearby, hotspot and same-Wi-Fi transfers are no longer held back by encryption.",
      "Preparing a large file to send is much quicker.",
      "If a nearby transfer is corrupted on the way, the sender now sees why it failed.",
    ],
  },
  {
    version: "1.0.80",
    date: "2026-11-30",
    notes: [
      "Respects your phone's reduce-motion setting: loading shimmers, pulses and the QR scan line stay still.",
      "Screen readers now announce when something is loading.",
      "No text smaller than 12pt anywhere in the app.",
      "Notification badges are easier to read in dark mode.",
    ],
  },
  {
    version: "1.0.79",
    date: "2026-11-30",
    notes: [
      "A fresh look: Zap now uses Material 3 Expressive with a calm neutral color palette.",
      "Rounder buttons, softer surfaces and clearer elevation in light and dark themes.",
      "Larger, easier-to-read text, with nothing smaller than 12pt.",
      "Status colors for success, warnings, nearby and friends are tuned to match the new palette.",
    ],
  },
  {
    version: "1.0.78",
    date: "2026-11-25",
    notes: [
      "Arabic language with right-to-left layout. Zap now follows your phone's language and light/dark setting until you pick one.",
      "Sending to an offline friend asks first, before anything is queued.",
      "History shows device names instead of long IDs.",
      "Clearer email verification, with a way to use a different address.",
      "Bigger tap targets, better screen reader labels and fixes for large text.",
      "Fixed onboarding sometimes closing the app.",
    ],
  },
  {
    version: "1.0.77",
    date: "2026-11-25",
    notes: [
      "Fixed LAN and nearby transfers that could hang or show an error instead of \"Cancelled\".",
    ],
  },
  {
    version: "1.0.76",
    date: "2026-11-25",
    notes: [
      "History shows all your transfers, not just the latest 50, and says \"No matches\" with a Clear filters button when a search finds nothing.",
      "Skipped files no longer show as Failed.",
      "Completion sound and vibration now play even with many transfers running or when you are on another tab.",
      "The incoming file prompt closes on its own if the sender cancels.",
      "Folders with unreadable items still share, and large folders show scan progress.",
      "More of the app is translated into Hindi.",
    ],
  },
  {
    version: "1.0.75",
    date: "2026-11-24",
    notes: [
      "Fixed cancelling a nearby transfer sometimes showing a connection error instead of \"Cancelled\".",
    ],
  },
  {
    version: "1.0.74",
    date: "2026-11-24",
    notes: [
      "Faster transfers: files are hashed while they send, small files travel in bundles, and large batches use several connections at once.",
      "Friends on the same Wi-Fi now send over an encrypted direct link.",
      "Dropped local transfers retry and resume on their own.",
      "Refreshed Home, History, Friends and Profile screens: cleaner transfer cards, an Open with menu with Reveal and Delete, Share in bulk select, and a storage breakdown on Profile.",
    ],
  },
  {
    version: "1.0.58",
    date: "2026-10-25",
    notes: [
      "Fixed sending files from Windows and macOS to Android devices.",
      "Improved local network detection on desktop for high-speed LAN Direct transfers.",
      "Better compatibility with Android scoped storage, with a fallback download folder.",
    ],
  },
  {
    version: "1.0.55",
    date: "2026-10-24",
    notes: [
      "Share via Zap opens the Friends and Nearby Devices picker straight away, without a route error.",
      "Desktop: a native, flush navigation pane on macOS and Windows replaces the floating sidebar.",
    ],
  },
  {
    version: "1.0.54",
    date: "2026-10-24",
    notes: [
      "Fixed vertical padding in the Recent Activity card.",
      "Improved connection stability and progress accuracy.",
    ],
  },
  {
    version: "1.0.53",
    date: "2026-10-24",
    notes: [
      "Fixed the connection resetting when the network path changed mid-transfer, and idle timeouts on warm connections.",
      "Progress now follows the bytes actually received on the device.",
      "Faster transfer startup and general reliability improvements.",
    ],
  },
  {
    version: "1.0.52",
    date: "2026-10-24",
    desktop: true,
    notes: [
      "Faster connection setup.",
      "Optional anonymous connection diagnostics to help improve transfer speeds, with controls in Settings and onboarding.",
      "Reliability updates for the universal macOS and Windows desktop apps.",
    ],
  },
];
