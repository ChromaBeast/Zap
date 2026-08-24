interface TickerMarqueeProps {
  items?: string[];
  theme?: "yellow" | "dark";
  reverse?: boolean;
}

const defaultItems = [
  "100+ MB/S LOCAL SPEED",
  "AES-256-GCM ENCRYPTED",
  "ANDROID & WINDOWS DIRECT",
  "ZERO CLOUD STORAGE",
  "WEBRTC P2P CHANNELS",
  "DIRECTORY TREES PRESERVED",
  "100% BIT-EXACT INTEGRITY",
  "NO FILE SIZE CAPS",
];

export function TickerMarquee({
  items = defaultItems,
  theme = "yellow",
  reverse = false,
}: TickerMarqueeProps) {
  const isYellow = theme === "yellow";

  return (
    <div
      className={`relative overflow-hidden py-3 border-y select-none ${
        isYellow
          ? "bg-[#f7c900] text-black border-black/20"
          : "bg-[#09090c] text-neutral-400 border-white/10"
      }`}
    >
      <div
        className={`flex whitespace-nowrap gap-8 font-mono text-xs md:text-sm font-bold tracking-widest uppercase ${
          reverse ? "animate-marquee-reverse" : "animate-marquee"
        }`}
      >
        {/* Double repeat for seamless looping */}
        {[...items, ...items].map((item, idx) => (
          <div key={idx} className="inline-flex items-center gap-6">
            <span>{item}</span>
            <span className={isYellow ? "text-black/60" : "text-[#f7c900]"}>
              ⚡
            </span>
          </div>
        ))}
      </div>
    </div>
  );
}
