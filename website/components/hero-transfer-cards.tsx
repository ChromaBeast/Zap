interface TransferCard {
  name: string;
  size: string;
  type: string;
  speed: string;
  route: string;
  icon: string;
  progress: number;
  rotation: string;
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
    rotation: "-rotate-3 hover:rotate-0",
  },
  {
    name: "Design_Assets_Folder/",
    size: "4.8 GB (342 files)",
    type: "Preserved Tree",
    speed: "95 MB/s",
    route: "Offline Hotspot",
    icon: "📁",
    progress: 88,
    rotation: "rotate-2 hover:rotate-0",
  },
  {
    name: "Database_Backup_Encrypted.sqlite",
    size: "2.1 GB",
    type: "AES-256-GCM",
    speed: "104 MB/s",
    route: "P2P WebRTC",
    icon: "🔒",
    progress: 100,
    rotation: "-rotate-1 hover:rotate-0",
  },
];

export function HeroTransferCards() {
  return (
    <div className="relative w-full max-w-4xl mx-auto my-12 grid grid-cols-1 md:grid-cols-3 gap-6 px-4">
      {mockTransfers.map((card, idx) => (
        <div
          key={idx}
          className={`relative group bg-[#111116] border border-white/10 hover:border-[#f7c900] rounded-2xl p-5 shadow-2xl transition-all duration-300 transform ${card.rotation} hover:scale-105 hover:z-20 cursor-default`}
        >
          {/* Top Tag & Route */}
          <div className="flex items-center justify-between text-[11px] font-mono mb-3">
            <span className="px-2 py-0.5 rounded-full bg-white/5 text-[#f7c900] border border-[#f7c900]/30 font-semibold uppercase tracking-wider">
              {card.route}
            </span>
            <span className="text-neutral-400 font-medium">{card.speed}</span>
          </div>

          {/* Icon & File Details */}
          <div className="flex items-start gap-3 my-2">
            <div className="w-10 h-10 rounded-xl bg-white/5 border border-white/10 flex items-center justify-center text-xl shrink-0 group-hover:scale-110 transition-transform">
              {card.icon}
            </div>
            <div className="overflow-hidden">
              <h4 className="text-white text-sm font-semibold truncate font-mono">
                {card.name}
              </h4>
              <p className="text-xs text-neutral-400 mt-0.5">
                {card.size} · {card.type}
              </p>
            </div>
          </div>

          {/* Progress Bar */}
          <div className="mt-4 pt-3 border-t border-white/5">
            <div className="w-full bg-white/10 h-1.5 rounded-full overflow-hidden">
              <div
                className="bg-[#f7c900] h-full rounded-full transition-all duration-500 shadow-[0_0_8px_#f7c900]"
                style={{ width: `${card.progress}%` }}
              />
            </div>
            <div className="flex items-center justify-between text-[10px] font-mono text-neutral-400 mt-2">
              <span className="text-emerald-400 flex items-center gap-1">
                ✓ Bit-exact match
              </span>
              <span>{card.progress === 100 ? "Completed" : `${card.progress}%`}</span>
            </div>
          </div>
        </div>
      ))}
    </div>
  );
}
