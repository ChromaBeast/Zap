import Link from "next/link";
import { LogoStage } from "@/components/logo-stage";
import { modes, proofPoints, features, howItWorks, securityPoints } from "./content";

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
            {securityPoints.map((point) => (
              <article key={point.title} className="trust-card trust-card--dark">
                <h3>{point.title}</h3>
                <p>{point.body}</p>
              </article>
            ))}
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
