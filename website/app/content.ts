export const links = {
  repo: "https://github.com/ChromaBeast/Zap",
  releases: "https://github.com/ChromaBeast/Zap/releases",
  issues: "https://github.com/ChromaBeast/Zap/issues",
  group: "https://groups.google.com/g/zap-alpha",
  optIn: "https://play.google.com/apps/testing/com.sheersh.zap",
  email: "mailto:hello@sheershjaiswal.in",
};

export const routes = [
  {
    name: "Remote",
    title: "Anywhere with internet",
    body: "Devices connect over WebRTC. Firebase only helps them find each other; the file itself goes straight across, with an optional TURN relay for hard networks.",
  },
  {
    name: "Friends",
    title: "People you already trust",
    body: "Add a friend once by their exact email. After they accept, you can send to them without scanning a code every time, and you can block anyone.",
  },
  {
    name: "Nearby",
    title: "No internet needed",
    body: "On the same Wi-Fi or a phone hotspot, devices find each other locally and transfer without leaving the network.",
  },
];

export const steps = [
  {
    title: "Pick who, then what",
    body: "Choose a device, a friend or a nearby receiver, then select files or whole folders. Auto picks the route; you can force Local or Remote.",
  },
  {
    title: "Confirm the connection",
    body: "Nearby sessions pair with a QR scan or verification code. Remote ones negotiate over WebRTC. The receiver gets a request to accept.",
  },
  {
    title: "Send and check",
    body: "Files stream directly between the devices and each one is checksummed on arrival. The result stays in your history.",
  },
];

export const details = [
  {
    title: "Folders stay folders",
    body: "Relative paths are preserved across Android and Windows.",
  },
  {
    title: "Duplicate handling",
    body: "Choose to overwrite, rename or skip before an incoming file is written.",
  },
  {
    title: "QR pairing",
    body: "Scan to pair with someone who is not in your friends list.",
  },
  {
    title: "Transfer history",
    body: "Past transfers are kept on your device, not on a server.",
  },
  {
    title: "Alerts you control",
    body: "Pick which notifications reach you, with quiet hours and per-friend overrides.",
  },
  {
    title: "Three themes",
    body: "Daylight, Eclipse and Midnight.",
  },
];

export const security = [
  {
    title: "Files skip the server",
    body: "Payloads go device to device. Cloud services handle sign-in and signaling, not file contents.",
  },
  {
    title: "Encrypted nearby sessions",
    body: "Nearby transfers use X25519 key exchange and AES-GCM encryption, paired with a verification code.",
  },
  {
    title: "Encrypted remote channels",
    body: "Remote transfers run over DTLS-encrypted WebRTC data channels, with an optional TURN relay that hides IP addresses.",
  },
];

export const screenshots = [
  {
    src: "/screenshots/01-share-anywhere.webp",
    alt: "Zap home screen with a Send files action, Receive and Scan QR shortcuts, and a connection selector.",
    title: "Home",
  },
  {
    src: "/screenshots/02-recipient-first.webp",
    alt: "Zap recipient picker with Auto, Local and Remote connection options and a Pixel device row.",
    title: "Choose a recipient",
  },
  {
    src: "/screenshots/03-choose-files.webp",
    alt: "Android file picker with three files selected to send in Zap.",
    title: "Choose files",
  },
  {
    src: "/screenshots/04-transfer-preferences.webp",
    alt: "Zap notification settings with switches for transfer completions and requests.",
    title: "Alerts",
  },
  {
    src: "/screenshots/05-choose-your-theme.webp",
    alt: "Zap appearance settings listing the Daylight, Eclipse and Midnight themes.",
    title: "Themes",
  },
];
