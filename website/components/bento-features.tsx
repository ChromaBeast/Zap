export function BentoFeatures() {
  return (
    <div className="bento-grid">
      {/* Bento Card 1: Zero Server Storage (Large) */}
      <div className="bento-card bento-card--featured">
        <div className="bento-card__glow" />
        <div className="bento-card__inner">
          <div className="bento-badge">
            <span>🛡️ Zero Cloud Intermediary</span>
          </div>
          <h3>Your files never touch our servers. Ever.</h3>
          <p>
            Traditional file transfer services upload your data to a central cloud
            bucket, index your filenames, and stream from their data centers. Zap
            uses direct device-to-device transport sockets. The only data our servers
            see is ephemeral signaling metadata to introduce your devices.
          </p>
          <div className="bento-visual bento-visual--serverless">
            <div className="serverless-flow">
              <span className="node">📱 Your Phone</span>
              <span className="flow-arrow">━━━━ ⚡ Direct Socket ━━━━▶</span>
              <span className="node">💻 Your PC</span>
            </div>
            <div className="serverless-cloud-status">
              <span className="crossed-out">☁️ Cloud Servers: 0 bytes stored</span>
            </div>
          </div>
        </div>
      </div>

      {/* Bento Card 2: Batch & Directory Preservation */}
      <div className="bento-card">
        <div className="bento-card__inner">
          <span className="bento-icon">📁</span>
          <h3>Folder Structure Preservation</h3>
          <p>
            Send entire nested directories. Zap preserves relative file paths
            intact across Android and Windows without forcing you to zip or unzip.
          </p>
          <div className="bento-code-snippet">
            <span>📂 project_v2/</span>
            <span className="sub-item">├── 🎬 raw_clips/scene1.mp4</span>
            <span className="sub-item">└── 🎨 assets/brand_tokens.json</span>
          </div>
        </div>
      </div>

      {/* Bento Card 3: Cryptographic Integrity */}
      <div className="bento-card">
        <div className="bento-card__inner">
          <span className="bento-icon">🔒</span>
          <h3>X25519 &amp; AES-256-GCM</h3>
          <p>
            Military-grade authenticated encryption on every chunk. Unique
            session nonces prevent packet tampering, replay attacks, and snooping.
          </p>
          <div className="bento-pill-stack">
            <span className="bento-pill">X25519 ECDH</span>
            <span className="bento-pill">AES-256-GCM</span>
            <span className="bento-pill">DTLS 1.3</span>
          </div>
        </div>
      </div>

      {/* Bento Card 4: Resumable Streaming */}
      <div className="bento-card">
        <div className="bento-card__inner">
          <span className="bento-icon">⚡</span>
          <h3>Durable Resumable Streaming</h3>
          <p>
            Wi-Fi dropped halfway through a 15 GB file? Zap tracks written chunk offsets
            and resumes immediately upon reconnection without starting over.
          </p>
          <div className="bento-mini-meter">
            <div className="bento-mini-meter__bar">
              <div className="bento-mini-meter__fill" style={{ width: "74%" }} />
            </div>
            <span>Auto-resumed at 74% (11.1 / 15.0 GB)</span>
          </div>
        </div>
      </div>

      {/* Bento Card 5: Local Drift Database */}
      <div className="bento-card">
        <div className="bento-card__inner">
          <span className="bento-icon">🗄️</span>
          <h3>Local Drift SQLite History</h3>
          <p>
            All transfer logs, checksum digests, and file paths are stored safely
            in a local SQLite database on your device. Search, filter, or wipe in one tap.
          </p>
          <div className="bento-db-tags">
            <span>✓ 100% Local</span>
            <span>✓ Full Text Search</span>
            <span>✓ 1-Tap Erasure</span>
          </div>
        </div>
      </div>

      {/* Bento Card 6: QR Pairing */}
      <div className="bento-card">
        <div className="bento-card__inner">
          <span className="bento-icon">📷</span>
          <h3>Zero-Friction QR Pairing</h3>
          <p>
            Point your camera, scan the recipient's dynamic QR code, and start
            streaming immediately. No account signup or email sharing required.
          </p>
          <div className="bento-qr-mock">
            <span className="bento-qr-tag">⚡ Scan &amp; Beam</span>
          </div>
        </div>
      </div>
    </div>
  );
}
