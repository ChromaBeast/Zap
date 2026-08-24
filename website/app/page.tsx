import Link from "next/link";
import { DeviceShowcase } from "@/components/device-showcase";

export default function HomePage() {
  return (
    <main className="page-root">
      {/* 1. Minimalist Hero */}
      <section className="hero">
        <div className="container">
          <div className="hero-badge">
            <span>Fast · Private · Android &amp; Windows</span>
          </div>

          <h1 className="hero-title">
            Send anything.
            <br />
            To any device.
            <br />
            <span className="hero-title__highlight">Instantly.</span>
          </h1>

          <p className="hero-subtitle">
            Fast, direct file sharing between Android and Windows. No cloud
            uploads, no file size limits, and zero quality loss.
          </p>

          <div className="hero-buttons">
            <Link
              href="https://github.com/ChromaBeast/Zap/releases"
              target="_blank"
              rel="noreferrer"
              className="btn btn--primary"
            >
              Download for Android &amp; Windows ↗
            </Link>
            <Link
              href="https://github.com/ChromaBeast/Zap"
              target="_blank"
              rel="noreferrer"
              className="btn btn--secondary"
            >
              GitHub Source
            </Link>
          </div>

          {/* Visual Device Stage */}
          <div className="hero-visual">
            <DeviceShowcase />
          </div>
        </div>
      </section>

      {/* 2. Core Value Pillars */}
      <section className="section" id="features">
        <div className="container">
          <div className="pillars-grid">
            <div className="pillar-card">
              <div className="pillar-icon">⚡</div>
              <h3>Zero limits</h3>
              <p>
                Send large 4K videos, massive photo collections, or entire folder
                structures in seconds. No cloud storage caps, no subscription tiers,
                and no compression.
              </p>
            </div>

            <div className="pillar-card">
              <div className="pillar-icon">📡</div>
              <h3>Works anywhere</h3>
              <p>
                Move files between devices in the same room even with zero internet
                connectivity, or send securely to friends across different networks
                worldwide.
              </p>
            </div>

            <div className="pillar-card">
              <div className="pillar-icon">🔒</div>
              <h3>Private by default</h3>
              <p>
                Files transfer directly from device to device. Your data never touches
                a central cloud server, cannot be inspected in transit, and is never
                tracked.
              </p>
            </div>
          </div>
        </div>
      </section>

      {/* 3. Simple 3-Step Experience */}
      <section className="section section--alt" id="how-it-works">
        <div className="container">
          <div className="section-head">
            <span className="section-label">HOW IT WORKS</span>
            <h2>Simple. Direct. Fast.</h2>
          </div>

          <div className="steps-grid">
            <div className="step-card">
              <span className="step-number">01</span>
              <h4>Select your files</h4>
              <p>Pick individual photos, large videos, or entire folder trees.</p>
            </div>

            <div className="step-card">
              <span className="step-number">02</span>
              <h4>Choose a device</h4>
              <p>Nearby Android and Windows devices appear automatically.</p>
            </div>

            <div className="step-card">
              <span className="step-number">03</span>
              <h4>Transferred</h4>
              <p>Files arrive at full local hardware speed with original quality intact.</p>
            </div>
          </div>
        </div>
      </section>

      {/* 4. Supported Platforms */}
      <section className="section" id="platforms">
        <div className="container">
          <div className="section-head">
            <span className="section-label">PLATFORMS</span>
            <h2>Made for your everyday devices.</h2>
          </div>

          <div className="platforms-grid">
            <div className="platform-card">
              <div className="platform-icon">📱</div>
              <h3>Android</h3>
              <p>Phones and tablets running Android 9.0 and newer.</p>
              <span className="platform-tag">Direct APK &amp; AAB</span>
            </div>

            <div className="platform-card">
              <div className="platform-icon">💻</div>
              <h3>Windows</h3>
              <p>Laptops, desktops, and workstations on Windows 10 and 11.</p>
              <span className="platform-tag">Native x64 Bundle</span>
            </div>
          </div>
        </div>
      </section>

      {/* 5. Clean Bottom CTA */}
      <section className="section section--cta">
        <div className="container">
          <div className="cta-box">
            <h2>Ready to move files without limits?</h2>
            <p>Zap is 100% free, open source, and built for speed.</p>
            <div className="cta-actions">
              <Link
                href="https://github.com/ChromaBeast/Zap/releases"
                target="_blank"
                rel="noreferrer"
                className="btn btn--primary"
              >
                Get Zap ↗
              </Link>
              <Link href="/privacy" className="btn btn--secondary">
                Privacy Policy
              </Link>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
