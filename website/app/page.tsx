import Link from "next/link";
import { TickerMarquee } from "@/components/ticker-marquee";
import { HeroTransferCards } from "@/components/hero-transfer-cards";
import { StatsGrid } from "@/components/stats-grid";
import { ModesShowcase } from "@/components/modes-showcase";
import { StepsSection } from "@/components/steps-section";
import { FeaturesBento } from "@/components/features-bento";
import { DownloadCta } from "@/components/download-cta";

export default function HomePage() {
  return (
    <main className="page-root">
      {/* 1. Mega High-Impact Hero Section */}
      <section className="hero-section">
        {/* Subtle Radial Glow */}
        <div className="hero-glow-orb" />

        <div className="hero-content-box">
          {/* Dashed Spec Pill Badge */}
          <div className="hero-pill-badge">
            <span className="pill-dot" />
            <span>P2P Direct Transfer Engine</span>
          </div>

          {/* Mega Display Typography */}
          <h1 className="hero-mega-headline">
            SEND ANYTHING. <br />
            <span className="text-signal-blue hero-underline">
              NO LIMITS.
            </span>{" "}
            INSTANTLY.
          </h1>

          {/* Subtitle */}
          <p className="hero-subtext">
            Direct device-to-device file transfer between Android and Windows. Zero cloud uploads, no file size caps, and 100% private.
          </p>

          {/* Call to Actions */}
          <div className="hero-cta-row">
            <Link href="#download" className="btn-hero-primary">
              <span>Download Free</span>
              <span className="arrow-icon">↗</span>
            </Link>

            <Link
              href="https://github.com/ChromaBeast/Zap"
              target="_blank"
              rel="noreferrer"
              className="btn-hero-secondary"
            >
              <span>GitHub Source</span>
              <span className="arrow-icon">↗</span>
            </Link>
          </div>

          {/* Floating Tilted Transfer Cards */}
          <HeroTransferCards />
        </div>
      </section>

      {/* 2. Kinetic Signal Blue Marquee Strip */}
      <TickerMarquee theme="signal-blue" />

      {/* 3. 3-Column Stats & Engineering Proof Points */}
      <StatsGrid />

      {/* 4. Transfer Modes Showcase */}
      <ModesShowcase />

      {/* 5. 3-Step Experience */}
      <StepsSection />

      {/* 6. Deep Features & Security Bento */}
      <FeaturesBento />

      {/* 7. Download Callout Section */}
      <DownloadCta />

      {/* 8. Dark Reverse Marquee before Footer */}
      <TickerMarquee theme="dark" reverse />
    </main>
  );
}
