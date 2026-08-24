const CAPABILITIES = [
  {
    title: "Batch & Directory Preservation",
    tag: "File System",
    description:
      "Send entire folders containing hundreds of subdirectories. Zap retains full relative path hierarchies across Android and Windows without requiring zip compression.",
  },
  {
    title: "Receiver Storage Preflight",
    tag: "Disk Protection",
    description:
      "Before any bytes stream across sockets, the receiver automatically checks target disk space and rejects transfers that would overflow available capacity.",
  },
  {
    title: "Streaming SHA-256 Checksums",
    tag: "Data Integrity",
    description:
      "Hashes are computed in real time during packet transit and cross-verified upon completion. Corrupted or truncated chunks trigger automatic retry.",
  },
  {
    title: "Durable Resumable Protocol",
    tag: "Resilience",
    description:
      "If a connection drops due to Wi-Fi roaming or sleep states, transfers preserve written byte offsets and resume from the exact interruption point.",
  },
  {
    title: "Drift SQLite Local Persistence",
    tag: "Database",
    description:
      "Complete transfer logs, checksum digests, and file history are stored locally in a private SQLite database. Zero history is stored on any server.",
  },
  {
    title: "Out-of-Band QR Pairing",
    tag: "Security",
    description:
      "Point your camera to verify public identity keys and transfer tokens directly from device screen to screen, preventing Man-in-the-Middle attacks.",
  },
];

export function CapabilitiesGrid() {
  return (
    <div className="capabilities-grid">
      {CAPABILITIES.map((cap) => (
        <div key={cap.title} className="capability-card">
          <div className="capability-card__header">
            <span className="capability-tag">{cap.tag}</span>
          </div>
          <h4>{cap.title}</h4>
          <p>{cap.description}</p>
        </div>
      ))}
    </div>
  );
}
