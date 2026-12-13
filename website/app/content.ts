export const links = {
  releases: "https://github.com/ChromaBeast/Zap/releases/latest",
  windows: "https://github.com/ChromaBeast/Zap/releases/latest/download/Zap-windows-x64-Setup.exe",
  macos: "https://github.com/ChromaBeast/Zap/releases/latest/download/Zap-macos-universal.dmg",
  issues: "https://github.com/ChromaBeast/Zap/issues",
  group: "https://groups.google.com/g/zap-alpha",
  optIn: "https://play.google.com/apps/testing/com.sheersh.zap",
  email: "mailto:hello@sheershjaiswal.in",
};

export const routes = [
  {
    name: "Remote",
    title: "Anywhere with internet",
    body: "The two devices connect directly over the internet and the file goes straight across. If a network blocks direct connections, an encrypted relay can carry the connection; relay servers cannot read file contents.",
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
    body: "Choose a device, a friend or a nearby receiver, then select files or whole folders. Auto picks the route; you can choose Nearby or Internet instead.",
  },
  {
    title: "Confirm the connection",
    body: "Nearby sessions pair with a QR scan or verification code. Remote ones connect automatically. The receiver gets a request to accept.",
  },
  {
    title: "Send and check",
    body: "Files stream directly between the devices and each one is checksummed on arrival. The result stays in your history.",
  },
];

export const security = [
  {
    title: "Files travel directly between devices",
    body: "Files travel directly between devices. If a network blocks direct connections, an encrypted relay can carry the connection; relay servers cannot read file contents. Our servers handle sign-in and helping devices find each other.",
  },
  {
    title: "Encrypted nearby sessions",
    body: "Nearby transfers use X25519 key exchange and AES-GCM encryption, paired with a verification code.",
  },
  {
    title: "Encrypted remote channels",
    body: "Remote transfers run over WebRTC data channels, which are encrypted with DTLS, and Zap also encrypts the file payload. An optional relay mode hides your IP address from the other side.",
  },
];

export const heroShot = {
  src: "/screenshots/home.webp",
  alt: "Zap home screen with three transfers in progress, a Send files button, and a Send to list of friends with Send buttons.",
  width: 904,
  height: 1482,
};

export const screenshots = [
  {
    src: "/screenshots/01-share-anywhere.webp",
    alt: "Zap home screen with transfers in progress, a Send files button and a Send to list of friends.",
    title: "Home",
  },
  {
    src: "/screenshots/02-send-anything.webp",
    alt: "Zap Share menu with Send files, Send text or link, and Show QR code.",
    title: "Share menu",
  },
  {
    src: "/screenshots/03-friends.webp",
    alt: "Zap Friends screen with a friend requests banner, a search box, and online and offline friends.",
    title: "Friends",
  },
  {
    src: "/screenshots/04-history.webp",
    alt: "Zap History screen with file type filters and sent and received transfers grouped by day.",
    title: "History",
  },
  {
    src: "/screenshots/05-connect-with-qr.webp",
    alt: "Zap My code screen with a QR code to scan and a Copy connection link button.",
    title: "My code",
  },
  {
    src: "/screenshots/06-choose-your-theme.webp",
    alt: "Zap theme picker with Match device, Daylight, Eclipse and Midnight.",
    title: "Themes",
  },
];

export const comparison = [
  {
    topic: "Getting started",
    cloud: "Upload first, then send a link once it finishes.",
    zap: "Starts as soon as the receiver accepts.",
  },
  {
    topic: "Where the file sits",
    cloud: "On someone else's server until the link expires.",
    zap: "On the two devices involved. A relay, if needed, only carries the encrypted connection.",
  },
  {
    topic: "Who can open it",
    cloud: "Usually anyone who gets the link.",
    zap: "The person you picked, after they accept.",
  },
  {
    topic: "Without internet",
    cloud: "Needs a connection to upload and to download.",
    zap: "Works over the same Wi-Fi or a phone hotspot.",
  },
];

export const faq = [
  {
    q: "Where do my files go?",
    a: "Files travel directly between devices. If a network blocks direct connections, an encrypted relay can carry the connection; relay servers cannot read file contents. Our servers handle sign-in and help the two devices find each other.",
  },
  {
    q: "Does it work without internet?",
    a: "Yes, for nearby transfers. If both devices are on the same Wi-Fi network or one is sharing a hotspot, Zap finds the other device locally and sends over that connection.",
  },
  {
    q: "Do I need an account?",
    a: "You sign in to use friends and remote transfers. Pairing with a QR code is for people who are not in your friends list.",
  },
  {
    q: "What happens if the connection drops?",
    a: "Each file is checked when it arrives, and your history shows what was received and what was not, so you know what to send again.",
  },
  {
    q: "Is there an iPhone version?",
    a: "Not yet. Zap runs on Windows, macOS and Android, with Android currently in closed testing.",
  },
  {
    q: "How do I get the Android app?",
    a: "Request access in the Android alpha section below. Add your Google account email, join the tester group, then opt in on Google Play.",
  },
];

export const specs = [
  { label: "Direct transport", value: "WebRTC data channels (DTLS), with an encrypted relay for networks that block direct connections" },
  { label: "Nearby encryption", value: "X25519 key exchange, AES-GCM, verification-code pairing" },
  { label: "Integrity", value: "SHA-256 checksum on every file when it arrives" },
  { label: "Offline", value: "Same Wi-Fi network or a phone hotspot, no internet needed" },
];

export const platforms = [
  {
    name: "Windows",
    requirement: "Windows 10 or 11, 64-bit",
    cta: "Download for Windows",
    href: "windows",
  },
  {
    name: "macOS",
    requirement: "macOS 12 or later, Apple silicon and Intel",
    cta: "Download for macOS",
    href: "macos",
  },
  {
    name: "Android",
    requirement: "Android 9 or later, closed alpha on Google Play",
    cta: "Request alpha access",
    href: "alpha",
  },
] as const;
