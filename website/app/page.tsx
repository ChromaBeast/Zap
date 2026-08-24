import Link from "next/link";
import { TransferSimulator } from "@/components/transfer-simulator";
import { ModeTabs } from "@/components/mode-tabs";
import { BentoFeatures } from "@/components/bento-features";
import { UseCasesSection } from "@/components/use-cases-section";
import { FaqAccordion } from "@/components/faq-accordion";

export default function HomePage() {
  return (
    <main className="main-wrapper">
      {/* Background Mesh Gradients */}
      <div className="bg-mesh" aria-hidden="true" />

      {/* Hero Section */}
      <section className="section hero-section">
        <div className="container">
          <div className="hero-header">
            <div className="hero-pill">
              <span className="hero-pill__pulse" />
              <span>Direct Peer-to-Peer File Transfer · Android &amp; Windows</span>
            </div>
            <h1 className="hero-title">
              Move files at native wire speed. <br />
              <span className="text-gradient">Zero cloud middleman.</span>
            </h1>
            <p className="hero-subtitle">
              Zap streams files and entire folder trees directly between your
              devices over local Wi-Fi, personal hotspots, or encrypted WebRTC
              channels. Your data never touches a server bucket.
            </p>
            <div className="hero-cta-row">
              <Link href="#simulator" className="button button--primary">
                Try Live Simulator ⚡
              </Link>
              <Link href="#modes" className="button button--ghost button--light">
                Explore Transfer Modes
              </Link>
            </div>
          </div>

          {/* Interactive Simulator Stage */}
          <div id="simulator" className="hero-simulator-wrapper">
            <TransferSimulator />
          </div>
        </div>
      </section>

      {/* Proof Stats Strip */}
      <section className="section section--compact proof-strip-section">
        <div className="container">
          <div className="proof-strip-grid">
            <div className="proof-box">
              <span className="proof-box__val">100+ MB/s</span>
              <span className="proof-box__label">Local Wi-Fi / LAN streaming</span>
            </div>
            <div className="proof-box">
              <span className="proof-box__val">0 Bytes</span>
              <span className="proof-box__label">File payload stored on servers</span>
            </div>
            <div className="proof-box">
              <span className="proof-box__val">AES-256-GCM</span>
              <span className="proof-box__label">Authenticated chunk encryption</span>
            </div>
            <div className="proof-box">
              <span className="proof-box__val">100% Offline</span>
              <span className="proof-box__label">Full hotspot &amp; LAN capability</span>
            </div>
          </div>
        </div>
      </section>

      {/* Human Stories / Real-World Scenarios */}
      <section className="section use-cases-section-wrap">
        <div className="container">
          <div className="section-head text-center">
            <p className="section-eyebrow">BUILT FOR REAL WORK</p>
            <h2 className="section-title">Why we built Zap.</h2>
            <p className="section-desc">
              We were tired of uploading multi-gigabyte project folders to cloud drives,
              waiting 20 minutes for uploads, generating links, and waiting another
              20 minutes to download. Zap fixes file sharing at the transport layer.
            </p>
          </div>
          <UseCasesSection />
        </div>
      </section>

      {/* Interactive Transfer Modes */}
      <section className="section modes-section" id="modes">
        <div className="container">
          <div className="section-head">
            <p className="section-eyebrow">ENGINEERED TRANSPORTS</p>
            <h2 className="section-title">Three paths. One seamless handoff.</h2>
            <p className="section-desc">
              Whether you are sitting next to a coworker without internet or
              sending datasets across continents, Zap automatically negotiates the optimal route.
            </p>
          </div>
          <ModeTabs />
        </div>
      </section>

      {/* Bento Grid Features */}
      <section className="section bento-section" id="features">
        <div className="container">
          <div className="section-head text-center">
            <p className="section-eyebrow">CORE CAPABILITIES</p>
            <h2 className="section-title">Everything a modern transfer engine needs.</h2>
            <p className="section-desc">
              Designed from the ground up with Flutter, Riverpod, Drift SQLite, and WebRTC.
            </p>
          </div>
          <BentoFeatures />
        </div>
      </section>

      {/* Frequently Asked Questions */}
      <section className="section faq-section" id="faq">
        <div className="container container--narrow">
          <div className="section-head text-center">
            <p className="section-eyebrow">TRANSPARENCY &amp; PRIVACY</p>
            <h2 className="section-title">Frequently asked questions</h2>
            <p className="section-desc">
              Direct, honest answers about privacy, encryption, and how your data is handled.
            </p>
          </div>
          <FaqAccordion />
        </div>
      </section>

      {/* Bottom CTA Banner */}
      <section className="section cta-section">
        <div className="container">
          <div className="cta-card">
            <div className="cta-card__glow" />
            <div className="cta-card__inner">
              <span className="cta-pill">⚡ Private &amp; Open</span>
              <h2>Ready for direct, lightning-fast file sharing?</h2>
              <p>
                Experience genuine peer-to-peer file transfer designed with integrity,
                privacy, and respect for your hardware.
              </p>
              <div className="button-row">
                <Link
                  href="mailto:hello@sheershjaiswal.in?subject=Zap%20Demo%20Inquiry"
                  className="button button--primary"
                >
                  Contact Developer
                </Link>
                <Link href="/privacy" className="button button--ghost button--light">
                  Read Privacy Policy
                </Link>
              </div>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
