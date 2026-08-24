import Link from "next/link";
import { AppPreview } from "@/components/app-preview";
import { TransportTabs } from "@/components/transport-tabs";
import { CapabilitiesGrid } from "@/components/capabilities-grid";
import { ArchitectureMatrix } from "@/components/architecture-matrix";

export default function HomePage() {
  return (
    <main className="page-root">
      {/* 1. Hero Section */}
      <section className="section hero-section">
        <div className="container">
          <div className="hero-content">
            <div className="status-badge">
              <span className="badge-bullet" />
              <span>Open Source · Flutter 3.44 · Android &amp; Windows</span>
            </div>

            <h1 className="hero-heading">
              Direct peer-to-peer file transfer.
              <br />
              <span className="hero-heading__accent">At native hardware wire speed.</span>
            </h1>

            <p className="hero-lead">
              Zap streams files and directory trees directly between devices over
              local Wi-Fi, offline hotspot, or WebRTC data channels. Zero server
              file storage. Zero arbitrary transfer size caps.
            </p>

            <div className="hero-actions">
              <Link
                href="https://github.com/ChromaBeast/Zap/releases"
                target="_blank"
                rel="noreferrer"
                className="button button--primary"
              >
                Download Release (v2.0.0) ↗
              </Link>
              <Link
                href="https://github.com/ChromaBeast/Zap"
                target="_blank"
                rel="noreferrer"
                className="button button--secondary"
              >
                View GitHub Repository
              </Link>
              <Link href="/privacy" className="button button--tertiary">
                Privacy Policy
              </Link>
            </div>
          </div>

          {/* Genuine App Preview Frame */}
          <div className="hero-app-preview">
            <AppPreview />
          </div>
        </div>
      </section>

      {/* 2. Key Telemetry Strip */}
      <section className="section section--metrics">
        <div className="container">
          <div className="metrics-grid">
            <div className="metric-box">
              <div className="metric-box__num">0 Bytes</div>
              <div className="metric-box__label">Server File Storage</div>
              <div className="metric-box__desc">Payloads stream directly device-to-device. Never stored in cloud buckets.</div>
            </div>

            <div className="metric-box">
              <div className="metric-box__num">120+ MB/s</div>
              <div className="metric-box__label">Local Transfer Rate</div>
              <div className="metric-box__desc">Saturates Gigabit LAN and Wi-Fi 6 without internet bandwidth throttling.</div>
            </div>

            <div className="metric-box">
              <div className="metric-box__num">AES-256-GCM</div>
              <div className="metric-box__label">Authenticated Encryption</div>
              <div className="metric-box__desc">X25519 ECDH key exchange with unique per-chunk nonces and replay protection.</div>
            </div>

            <div className="metric-box">
              <div className="metric-box__num">100% Offline</div>
              <div className="metric-box__label">Zero Internet Required</div>
              <div className="metric-box__desc">Full discovery and streaming over local Wi-Fi router or personal mobile hotspot.</div>
            </div>
          </div>
        </div>
      </section>

      {/* 3. Transport Pipelines */}
      <section className="section" id="transports">
        <div className="container">
          <div className="section-header">
            <div className="section-tag">ENGINEERED PROTOCOLS</div>
            <h2 className="section-title">Three transport paths. Optimized automatically.</h2>
            <p className="section-description">
              Zap inspects local network topology, discovery broadcasts, and signaling
              routes to establish the most direct connection available.
            </p>
          </div>
          <TransportTabs />
        </div>
      </section>

      {/* 4. Architecture Comparison Matrix */}
      <section className="section" id="architecture">
        <div className="container">
          <div className="section-header">
            <div className="section-tag">SYSTEM ARCHITECTURE</div>
            <h2 className="section-title">How Zap compares to traditional transfer methods.</h2>
            <p className="section-description">
              Eliminating the middleman removes server upload bottlenecks, bandwidth fees,
              and cloud privacy exposures.
            </p>
          </div>
          <ArchitectureMatrix />
        </div>
      </section>

      {/* 5. Capabilities & Feature Matrix */}
      <section className="section" id="capabilities">
        <div className="container">
          <div className="section-header">
            <div className="section-tag">CORE CAPABILITIES</div>
            <h2 className="section-title">Built for high-throughput reliability.</h2>
            <p className="section-description">
              Engineered with Flutter, Riverpod, and Drift SQLite for production reliability
              across mobile and desktop.
            </p>
          </div>
          <CapabilitiesGrid />
        </div>
      </section>

      {/* 6. Security & Cryptographic Integrity */}
      <section className="section section--security" id="security">
        <div className="container">
          <div className="security-card">
            <div className="section-tag">SECURITY &amp; PRIVACY</div>
            <h2 className="section-title">Zero-Knowledge cryptographic architecture.</h2>
            <div className="security-details-grid">
              <div className="security-item">
                <strong>End-to-End Cryptography</strong>
                <p>
                  Nearby transfers authenticate with X25519 identity keys and encrypt
                  every chunk with AES-256-GCM. Remote transfers use DTLS 1.3 over WebRTC.
                </p>
              </div>
              <div className="security-item">
                <strong>In-Flight SHA-256 Validation</strong>
                <p>
                  Every file computes cryptographic hashes in real time during transfer.
                  Incoming files are verified bit-by-bit before saving to disk.
                </p>
              </div>
              <div className="security-item">
                <strong>Complete Server-Side Erasure</strong>
                <p>
                  Account profiles, friend connections, and signaling history can be
                  permanently wiped at any time with a single tap via Cloud Functions.
                </p>
              </div>
              <div className="security-item">
                <strong>Granular App Permissions</strong>
                <p>
                  Complies strictly with Android 13/14+ photo picker APIs and nearby Wi-Fi
                  permissions without requiring broad external storage permissions.
                </p>
              </div>
            </div>

            <div className="security-action-row">
              <Link href="/privacy" className="button button--secondary">
                Read Canonical Privacy Policy ↗
              </Link>
              <Link
                href="https://github.com/ChromaBeast/Zap/blob/main/docs/security_audit_nearby_transport.md"
                target="_blank"
                rel="noreferrer"
                className="button button--tertiary"
              >
                View Nearby Security Audit Spec
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* 7. Download & Distribution */}
      <section className="section section--download" id="download">
        <div className="container">
          <div className="download-panel">
            <div className="download-panel__info">
              <h2>Get Zap for Android &amp; Windows</h2>
              <p>
                Install the native release bundle on your mobile device and desktop
                workstation to start sharing files over local and remote networks.
              </p>
              <div className="platform-badges">
                <span className="platform-badge">Android 9.0+ (APK / AAB)</span>
                <span className="platform-badge">Windows 10 / 11 (x64)</span>
                <span className="platform-badge">16 KB Page Aligned</span>
              </div>
            </div>

            <div className="download-panel__actions">
              <Link
                href="https://github.com/ChromaBeast/Zap/releases"
                target="_blank"
                rel="noreferrer"
                className="button button--primary"
              >
                GitHub Releases ↗
              </Link>
              <Link
                href="mailto:hello@sheershjaiswal.in?subject=Zap%20Feedback"
                className="button button--tertiary"
              >
                Contact Developer
              </Link>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
