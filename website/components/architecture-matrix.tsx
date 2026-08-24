export function ArchitectureMatrix() {
  const rows = [
    {
      feature: "Transfer Route",
      zap: "Direct TCP Socket / WebRTC",
      cloud: "Server Bucket Upload & Download",
      osLocked: "Proprietary Wi-Fi Direct",
    },
    {
      feature: "Cloud Payload Storage",
      zap: "0 Bytes (Never stored)",
      cloud: "Stored on 3rd-party servers",
      osLocked: "None",
    },
    {
      feature: "Cross-Platform Support",
      zap: "Android + Windows (Open)",
      cloud: "Web/Apps (Slow upload)",
      osLocked: "Single Ecosystem Only",
    },
    {
      feature: "Offline Functionality",
      zap: "100% (No Internet needed)",
      cloud: "0% (Fails without Internet)",
      osLocked: "Varies",
    },
    {
      feature: "Payload Encryption",
      zap: "X25519 + AES-256-GCM / DTLS",
      cloud: "Server-side or TLS in transit",
      osLocked: "Proprietary handshake",
    },
    {
      feature: "Integrity Verification",
      zap: "SHA-256 In-Flight Hash",
      cloud: "Manual checksums",
      osLocked: "Black box",
    },
  ];

  return (
    <div className="matrix-wrapper">
      <div className="matrix-table-container">
        <table className="matrix-table">
          <thead>
            <tr>
              <th>Architecture Feature</th>
              <th className="th--highlight">Zap P2P</th>
              <th>Cloud Storage (Drive / WeTransfer)</th>
              <th>OS-Locked (AirDrop / Quick Share)</th>
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <tr key={row.feature}>
                <td className="td-feature">{row.feature}</td>
                <td className="td-zap">
                  <span className="zap-cell">✓ {row.zap}</span>
                </td>
                <td className="td-other">{row.cloud}</td>
                <td className="td-other">{row.osLocked}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
