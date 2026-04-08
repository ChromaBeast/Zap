import Link from "next/link";
import { LogoStage } from "@/components/logo-stage";

const modes = [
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

const proofPoints = [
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

const features = [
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

const howItWorks = [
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

export default function HomePage() {
  return (
    <main>
      {/* Hero */}
      <section className="section section--dark hero">
        <div className="container hero__grid">
          <div className="hero__copy">
            <p className="eyebrow">ULTRA-FAST FILE SHARING</p>
            <h1>Transfer files at lightning speed.</h1>
            <p className="hero__lede">
              Zap moves files between your devices, trusted friends, and nearby
              peers — directly, securely, and without turning every transfer
              into a public upload.
            </p>
            <div className="button-row">
              <Link href="#modes" className="button button--primary">
                See how it works
              </Link>
              <Link href="/privacy" className="button button--ghost button--light">
                Privacy policy
              </Link>
            </div>
            <ul className="hero__signals">
              <li>No public-link theater</li>
              <li>End-to-end encrypted nearby mode</li>
              <li>Works without internet</li>
            </ul>
          </div>

          <div className="hero__visual">
            <LogoStage tone="dark" />
          </div>
        </div>
      </section>

      {/* Proof points */}
      <section className="section section--light">
        <div className="container proof-grid">
          {proofPoints.map((point) => (
            <article key={point.label} className="proof-card">
              <p className="proof-card__label">{point.label}</p>
              <h2>{point.value}</h2>
              <p>{point.detail}</p>
            </article>
          ))}
        </div>
      </section>

      {/* What Zap is */}
      <section className="section section--light narrative-block">
        <div className="container narrative-block__grid">
          <div>
            <p className="eyebrow eyebrow--dark">WHAT ZAP IS</p>
            <h2>Direct transfer. No upload theater. Real control.</h2>
          </div>
          <div className="narrative-block__body">
            <p>
              Most "file sharing" apps route your files through a generic cloud
              bucket, hand you a link, and call it sharing. Zap doesn't.
              Every transfer goes directly from sender to receiver — over
              WebRTC, over a verified friend session, or over an encrypted
              local channel.
            </p>
            <p>
              You decide the route. You see who you are connected to. Your
              files don't sit on a server waiting to expire.
            </p>
          </div>
        </div>
      </section>

      {/* Transfer modes */}
      <section className="section section--dark" id="modes">
        <div className="container">
          <div className="section-heading">
            <p className="eyebrow">TRANSFER MODES</p>
            <h2>Three paths. One direct handoff.</h2>
          </div>
          <div className="mode-grid">
            {modes.map((mode) => (
              <article key={mode.title} className="mode-card">
                <span className="mode-card__icon" aria-hidden="true">{mode.icon}</span>
                <h3>{mode.title}</h3>
                <p>{mode.body}</p>
              </article>
            ))}
          </div>
        </div>
      </section>

      {/* App preview */}
      <section className="section section--light showcase">
        <div className="container showcase__grid">
          <div className="showcase__device">
            <div className="device-frame">
              <div className="device-frame__header" />
              <div className="device-frame__body">
                <p className="device-frame__eyebrow">ZAP / SEND</p>
                <h3>Remote, nearby, or friend transfer.</h3>
                <div className="device-frame__hero-card">
                  <div className="device-frame__hero-card-inner">
                    <span className="device-frame__bolt" aria-hidden="true">⚡</span>
                  </div>
                </div>
                <div className="device-frame__chips">
                  <span>Remote</span>
                  <span>Nearby</span>
                  <span>Friends</span>
                </div>
                <div className="device-frame__list">
                  <span />
                  <span />
                  <span />
                </div>
                <button>Start transfer</button>
              </div>
            </div>
          </div>
          <div className="showcase__copy">
            <p className="eyebrow eyebrow--dark">THE APP</p>
            <h2>Built for Flutter. Fast on every platform.</h2>
            <p>
              Zap runs on Android, iOS, and Windows. The same transfer engine
              powers all three platforms — WebRTC for remote, local HTTP for
              nearby, and a friend graph backed by Firebase for social sharing.
            </p>
            <p>
              Shorebird keeps the app updatable over-the-air. GetX manages
              routing and controller lifecycle. Drift persists your transfer
              history reliably across restarts.
            </p>
          </div>
        </div>
      </section>

      {/* Features grid */}
      <section className="section section--dark" id="features">
        <div className="container">
          <div className="section-heading">
            <p className="eyebrow">FEATURES</p>
            <h2>Everything a real transfer needs.</h2>
          </div>
          <div className="features-grid">
            {features.map((f) => (
              <article key={f.title} className="feature-card">
                <h3>{f.title}</h3>
                <p>{f.body}</p>
              </article>
            ))}
          </div>
        </div>
      </section>

      {/* How it works */}
      <section className="section section--light" id="demo">
        <div className="container demo-grid">
          <div className="section-heading section-heading--compact">
            <p className="eyebrow eyebrow--dark">HOW IT WORKS</p>
            <h2>Three steps to a completed transfer.</h2>
          </div>

          <div className="demo-timeline">
            {howItWorks.map((item) => (
              <article key={item.step} className="timeline-card">
                <p className="timeline-card__step">{item.step}</p>
                <div>
                  <h3>{item.title}</h3>
                  <p>{item.body}</p>
                </div>
              </article>
            ))}
          </div>
        </div>
      </section>

      {/* Trust model */}
      <section className="section section--dark" id="trust">
        <div className="container trust-grid">
          <div>
            <p className="eyebrow">SECURITY MODEL</p>
            <h2>Encrypted. Verified. Yours.</h2>
          </div>
          <div className="trust-grid__cards">
            <article className="trust-card trust-card--dark">
              <h3>End-to-end encrypted nearby</h3>
              <p>X25519 device identity keys and AES-GCM encrypted payloads protect every offline nearby session from discovery to delivery.</p>
            </article>
            <article className="trust-card trust-card--dark">
              <h3>Verification code pairing</h3>
              <p>Both devices confirm a shared code before a session opens. You see who you are connecting to — always.</p>
            </article>
            <article className="trust-card trust-card--dark">
              <h3>No server-side file storage</h3>
              <p>Zap does not hold your files. Firebase handles auth and signaling only. Your data moves between devices, not through ours.</p>
            </article>
          </div>
        </div>
      </section>

      {/* CTA */}
      <section className="section section--light cta-band">
        <div className="container cta-band__inner">
          <div>
            <p className="eyebrow eyebrow--dark">GET ZAP</p>
            <h2>Fast, direct, and honest file transfer.</h2>
          </div>
          <div className="button-row">
            <Link href="mailto:hello@sheershjaiswal.in?subject=Zap%20App" className="button button--primary">
              Contact us
            </Link>
            <Link href="/privacy" className="button button--ghost button--dark">
              Privacy policy
            </Link>
          </div>
        </div>
      </section>
    </main>
  );
}
