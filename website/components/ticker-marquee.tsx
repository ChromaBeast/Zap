interface TickerMarqueeProps {
  items?: string[];
  theme?: "signal-blue" | "dark";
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
  theme = "signal-blue",
  reverse = false,
}: TickerMarqueeProps) {
  const containerClass =
    theme === "signal-blue"
      ? "marquee-strip marquee-signal-blue"
      : "marquee-strip marquee-dark";
  const animClass = reverse ? "marquee-track marquee-reverse" : "marquee-track";

  return (
    <div className={containerClass} aria-hidden="true">
      <div className={animClass}>
        {[...items, ...items].map((item, idx) => (
          <div key={idx} className="marquee-item">
            <span>{item}</span>
            <span className="marquee-spark">⚡</span>
          </div>
        ))}
      </div>
    </div>
  );
}
