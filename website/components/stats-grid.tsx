interface StatItem {
  number: string;
  unit?: string;
  title: string;
  badge: string;
  description: string;
}

const stats: StatItem[] = [
  {
    number: "3",
    unit: "Paths",
    badge: "○ Architecture",
    title: "Independent Transfer Routes",
    description:
      "Seamlessly fall back between WebRTC remote data channels, local Wi-Fi LAN streaming, and zero-network offline hotspot.",
  },
  {
    number: "256",
    unit: "Bit",
    badge: "○ Cryptography",
    title: "Authenticated AES-GCM",
    description:
      "Per-packet nonces and X25519 ECDH key exchange prevent replay attacks and man-in-the-middle tampering.",
  },
  {
    number: "100",
    unit: "%",
    badge: "○ Integrity",
    title: "Bit-Exact SHA-256 Matches",
    description:
      "Cryptographic digests are calculated during stream writing, validating zero file corruption upon arrival.",
  },
];

export function StatsGrid() {
  return (
    <section id="overview" className="section-dark stats-section">
      <div className="site-container">
        {/* Section Header */}
        <div className="section-head-split">
          <div>
            <span className="dashed-badge">● Engineering Truths</span>
            <h2 className="section-title">
              Built for speed. <br />
              <span className="text-secondary-muted">
                Engineered for absolute privacy.
              </span>
            </h2>
          </div>
          <p className="section-desc-inline">
            Zap bypasses cloud storage completely. Devices speak directly over socket protocols with zero middleman inspection.
          </p>
        </div>

        {/* 3-Column Stats Grid */}
        <div className="stats-cards-grid">
          {stats.map((stat, idx) => (
            <div key={idx} className="stat-box-card">
              <div>
                <div className="stat-card-header">
                  <span className="stat-badge-text">{stat.badge}</span>
                  <span className="stat-circle-icon">↗</span>
                </div>

                <div className="stat-number-row">
                  <span className="stat-huge-number">{stat.number}</span>
                  {stat.unit && (
                    <span className="stat-unit-text">{stat.unit}</span>
                  )}
                </div>

                <h3 className="stat-card-title">{stat.title}</h3>
                <p className="stat-card-desc">{stat.description}</p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
