import Link from "next/link";

interface StatItem {
  number: string;
  unit?: string;
  title: string;
  badge: string;
  description: string;
  link?: string;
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
    <section id="overview" className="relative py-20 px-4 bg-[#0a0a0d] border-b border-white/10">
      <div className="max-w-6xl mx-auto">
        {/* Section Header */}
        <div className="flex flex-col md:flex-row md:items-end justify-between mb-12 gap-4">
          <div>
            <span className="inline-flex items-center gap-2 px-3 py-1 rounded-full border border-dashed border-[#f7c900]/50 text-[#f7c900] font-mono text-xs uppercase tracking-widest mb-3">
              ● Engineering Truths
            </span>
            <h2 className="text-3xl md:text-5xl font-bold font-sans tracking-tight text-white">
              Built for speed. <br className="hidden sm:inline" />
              <span className="text-neutral-400">Engineered for absolute privacy.</span>
            </h2>
          </div>
          <p className="text-sm text-neutral-400 max-w-sm font-sans">
            Zap bypasses cloud storage completely. Devices speak directly over socket protocols with zero middleman inspection.
          </p>
        </div>

        {/* 3-Column Stats Grid */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          {stats.map((stat, idx) => (
            <div
              key={idx}
              className="relative group bg-[#111116] border border-white/10 hover:border-white/20 p-8 rounded-2xl flex flex-col justify-between transition-all hover:bg-[#15151c]"
            >
              <div>
                <div className="flex items-center justify-between mb-6">
                  <span className="text-xs font-mono text-neutral-400 uppercase tracking-wider">
                    {stat.badge}
                  </span>
                  <span className="w-8 h-8 rounded-full border border-dashed border-white/20 flex items-center justify-center text-xs text-neutral-400 group-hover:border-[#f7c900] group-hover:text-[#f7c900] transition-colors">
                    ↗
                  </span>
                </div>

                <div className="flex items-baseline gap-2 mb-4">
                  <span className="text-5xl md:text-6xl font-bold font-mono tracking-tight text-white group-hover:text-[#f7c900] transition-colors">
                    {stat.number}
                  </span>
                  {stat.unit && (
                    <span className="text-lg font-mono text-neutral-400 uppercase">
                      {stat.unit}
                    </span>
                  )}
                </div>

                <h3 className="text-lg font-semibold text-white mb-2">
                  {stat.title}
                </h3>
                <p className="text-xs md:text-sm text-neutral-400 leading-relaxed">
                  {stat.description}
                </p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
