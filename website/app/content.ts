export const modes = [
  {
    icon: "⚡",
    title: "Remote transfer",
    body:
      "Direct device-to-device streaming over WebRTC data channels with Firebase-signaled connection negotiation and optional TURN relay.",
  },
  {
    icon: "👥",
    title: "Friend sessions",
    body:
      "Persistent identity pairing and mutual friend requests. Initiate direct transfers to trusted devices without recurring QR scans.",
  },
  {
    icon: "📡",
    title: "Offline nearby",
    body:
      "Local Wi-Fi and hotspot transfers using UDP presence and Network Service Discovery (NSD) — zero internet connectivity required.",
  },
];

export const proofPoints = [
  {
    label: "Transfer routes",
    value: "3",
    detail: "WebRTC · Direct LAN · Offline hotspot",
  },
  {
    label: "Payload encryption",
    value: "AES-256-GCM",
    detail: "X25519 ECDH key exchange & per-packet nonces",
  },
  {
    label: "Data integrity",
    value: "SHA-256",
    detail: "Cryptographic hash verification on every file",
  },
];

export const features = [
  {
    title: "Batch & folder preservation",
    body: "Transfer entire directory structures with relative paths preserved across platforms.",
  },
  {
    title: "Duplicate resolution",
    body: "Explicit overwrite, rename, or skip prompts before writing incoming files.",
  },
  {
    title: "Local database history",
    body: "Drift SQLite persistence for session logs, checksum audits, and file paths.",
  },
  {
    title: "Resumable streaming",
    body: "Chunked transfer protocol with resume capability on interrupted connections.",
  },
  {
    title: "QR safety pairing",
    body: "Out-of-band identity key and fingerprint validation via camera scan.",
  },
  {
    title: "Receiver storage preflight",
    body: "Validates available target disk space before socket streaming begins.",
  },
];

export const howItWorks = [
  {
    step: "01",
    title: "Select route & payload",
    body: "Pick files or folders and select Remote (WebRTC), Friends, or Local Nearby discovery.",
  },
  {
    step: "02",
    title: "Verify session handshake",
    body: "Perform X25519 key exchange or WebRTC SDP negotiation with fingerprint verification.",
  },
  {
    step: "03",
    title: "Stream & verify checksum",
    body: "Payload streams directly between devices. SHA-256 digests validate integrity on arrival.",
  },
];

export const securityPoints = [
  {
    title: "Zero server-side file storage",
    body: "File payloads never transit or get stored on central servers. Cloud services handle only authentication and signaling.",
  },
  {
    title: "Authenticated encryption",
    body: "Nearby transfers use X25519 ECDH keys with AES-256-GCM authenticated encryption and nonces to prevent replay attacks.",
  },
  {
    title: "WebRTC DTLS / SRTP",
    body: "Remote transfers run over DTLS-encrypted WebRTC channels with optional TURN privacy relay to mask IP addresses.",
  },
];
