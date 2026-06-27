export const modes = [
  {
    icon: "⚡",
    title: "Remote transfer",
    body:
      "Device-to-device file transfer over Firebase-signaled WebRTC. Your files travel a direct peer path — no relay, no cloud storage step.",
  },
  {
    icon: "👥",
    title: "Friend-based sharing",
    body:
      "Add friends once. Send to them directly with a request/accept flow that keeps discovery controlled and personal.",
  },
  {
    icon: "📡",
    title: "Offline nearby",
    body:
      "Same network or personal hotspot? Zap uses local UDP discovery and an encrypted HTTP session — no internet required.",
  },
];

export const proofPoints = [
  {
    label: "Transfer modes",
    value: "3",
    detail: "Remote · Friends · Nearby",
  },
  {
    label: "Encryption",
    value: "AES-GCM",
    detail: "X25519 identity keys, per-session payloads",
  },
  {
    label: "Integrity",
    value: "Verified",
    detail: "Checksum on every file, every transfer",
  },
];

export const features = [
  {
    title: "Batch transfers & folder support",
    body: "Send multiple files or entire folder trees with relative-path preservation intact.",
  },
  {
    title: "Duplicate handling",
    body: "Keep both, replace, or skip — Zap surfaces the choice and respects your decision.",
  },
  {
    title: "Persistent history",
    body: "Every transfer is logged. Open, reveal, resend, remove, or delete from one view.",
  },
  {
    title: "Durable recovery",
    body: "Interrupted transfers resume where they left off. Progress is not discarded.",
  },
  {
    title: "QR pairing",
    body: "Scan to connect. No account sharing, no link forwarding.",
  },
  {
    title: "Storage preflight",
    body: "Receiver-side space check before the transfer begins — no mid-transfer surprises.",
  },
];

export const howItWorks = [
  {
    step: "01",
    title: "Pick your route",
    body: "Choose Remote for cross-network transfers, Friends for trusted contacts, or Nearby for offline local sharing.",
  },
  {
    step: "02",
    title: "Pair with confidence",
    body: "QR code, friend identity, or local discovery — each path shows you exactly who you are connecting to before a byte moves.",
  },
  {
    step: "03",
    title: "Files land verified",
    body: "Checksum validation confirms every file arrived intact. History records the session. Recovery handles anything that interrupted.",
  },
];

export const securityPoints = [
  {
    title: "End-to-end encrypted nearby",
    body: "X25519 device identity keys and AES-GCM encrypted payloads protect every offline nearby session from discovery to delivery.",
  },
  {
    title: "Verification code pairing",
    body: "Both devices confirm a shared code before a session opens. You see who you are connecting to — always.",
  },
  {
    title: "No server-side file storage",
    body: "Zap does not hold your files. Firebase handles auth and signaling only. Your data moves between devices, not through ours.",
  },
];
