interface TransferCard {
  name: string;
  size: string;
  type: string;
  speed: string;
  route: string;
  icon: string;
  progress: number;
  tiltClass: string;
}

const mockTransfers: TransferCard[] = [
  {
    name: "Cinema_4K_DCI_Master.mov",
    size: "18.4 GB",
    type: "ProRes 422 HQ",
    speed: "118 MB/s",
    route: "Direct LAN Stream",
    icon: "🎬",
    progress: 100,
    tiltClass: "card-tilt-left",
  },
  {
    name: "Design_Assets_Folder/",
    size: "4.8 GB (342 files)",
    type: "Preserved Tree",
    speed: "95 MB/s",
    route: "Offline Hotspot",
    icon: "📁",
    progress: 88,
    tiltClass: "card-tilt-right",
  },
  {
    name: "Database_Backup_Encrypted.sqlite",
    size: "2.1 GB",
    type: "AES-256-GCM",
    speed: "104 MB/s",
    route: "P2P WebRTC",
    icon: "🔒",
    progress: 100,
    tiltClass: "card-tilt-subtle",
  },
];

export function HeroTransferCards() {
  return (
    <div className="hero-cards-stage">
      {mockTransfers.map((card, idx) => (
        <div key={idx} className={`hero-transfer-card ${card.tiltClass}`}>
          {/* Top Tag & Route */}
          <div className="card-top-row">
            <span className="card-route-label">{card.route}</span>
            <span className="card-speed-label">{card.speed}</span>
          </div>

          {/* Icon & File Details */}
          <div className="card-file-body">
            <div className="card-file-icon">{card.icon}</div>
            <div className="card-file-details">
              <h4 className="card-file-name">{card.name}</h4>
              <p className="card-file-meta">
                {card.size} · {card.type}
              </p>
            </div>
          </div>

          {/* Progress Bar */}
          <div className="card-progress-box">
            <div className="card-progress-track">
              <div
                className="card-progress-bar"
                style={{ width: `${card.progress}%` }}
              />
            </div>
            <div className="card-progress-meta">
              <span className="text-verified">✓ Bit-exact match</span>
              <span>{card.progress === 100 ? "Completed" : `${card.progress}%`}</span>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}
