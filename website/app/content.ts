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
    icon: "📁",
    title: "Directory Tree Preservation",
    body: "Transfer entire folder hierarchies across Android and Windows with relative paths preserved.",
  },
  {
    icon: "⚡",
    title: "Resumable Chunk Streaming",
    body: "Fault-tolerant socket protocol with automatic resume capability on interrupted connections.",
  },
  {
    icon: "🛡️",
    title: "Smart Duplicate Resolution",
    body: "Explicit overwrite, rename, or skip prompts before writing incoming files to protect your data.",
  },
  {
    icon: "💾",
    title: "Target Disk Preflight",
    body: "Verifies available destination storage before socket streaming begins to prevent partial writes.",
  },
  {
    icon: "📷",
    title: "Camera QR Safety Pairing",
    body: "Instant out-of-band identity key and cryptographic fingerprint validation via camera scan.",
  },
  {
    icon: "🗄️",
    title: "Local SQLite Audit Trail",
    body: "Drift-backed local persistence for session logs, checksum audits, and complete transfer history.",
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
    tag: "01 · Storage Architecture",
    title: "Zero Server-Side Storage",
    body: "File payloads stream strictly device-to-device and never touch central servers. Cloud services handle only authentication and signaling.",
  },
  {
    tag: "02 · Cryptographic Core",
    title: "AES-256-GCM & X25519 ECDH",
    body: "Nearby transfers use ephemeral X25519 ECDH key exchange with AES-256-GCM encryption and per-chunk nonces to prevent replay attacks.",
  },
  {
    tag: "03 · Transport Security",
    title: "DTLS-Encrypted Channels",
    body: "Remote transfers run over DTLS-encrypted WebRTC channels with optional TURN privacy relay to mask IP addresses on public networks.",
  },
];
