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
              Direct device-to-device
              <br />
              <span className="hero-heading__accent">file transfer, without the middleman.</span>
            </h1>

            <p className="hero-lead">
              Zap streams files and directory trees directly between devices over
              local Wi-Fi, offline hotspot, or WebRTC data channels — encrypted
              end-to-end with zero server-side file storage.
            </p>

            <div className="hero-actions">
              <Link
                href="https://github.com/ChromaBeast/Zap"
                target="_blank"
                rel="noreferrer"
                className="button button--primary"
              >
                View on GitHub ↗
              </Link>
              <Link
                href="https://github.com/ChromaBeast/Zap/releases"
                target="_blank"
                rel="noreferrer"
                className="button button--secondary"
              >
                Releases &amp; Binaries
              </Link>
              <Link href="/privacy" className="button button--tertiary">
                Privacy Policy
              </Link>
            </div>
          </div>

          {/* App UI Preview */}
          <div className="hero-app-preview">
            <AppPreview />
          </div>
        </div>
      </section>

      {/* 2. Key Facts Strip */}
      <section className="section section--metrics">
        <div className="container">
          <div className="metrics-grid">
            <div className="metric-box">
              <div className="metric-box__num">0 Bytes</div>
              <div className="metric-box__label">Server File Storage</div>
              <div className="metric-box__desc">Payloads stream device-to-device. Nothing is stored on any server.</div>
            </div>

            <div className="metric-box">
              <div className="metric-box__num">Local Wire Speed</div>
              <div className="metric-box__label">No Internet Throttle</div>
              <div className="metric-box__desc">Transfers run over direct TCP sockets on your local network at hardware line rate.</div>
            </div>

            <div className="metric-box">
              <div className="metric-box__num">AES-256-GCM</div>
              <div className="metric-box__label">Authenticated Encryption</div>
              <div className="metric-box__desc">X25519 ECDH key exchange with unique per-chunk nonces and per-session keys.</div>
            </div>

            <div className="metric-box">
              <div className="metric-box__num">100% Offline</div>
              <div className="metric-box__label">No Internet Required</div>
              <div className="metric-box__desc">Full discovery and streaming over a shared Wi-Fi router or mobile hotspot.</div>
            </div>
          </div>
        </div>
      </section>

      {/* 3. Transport Pipelines */}
      <section className="section" id="transports">
        <div className="container">
          <div className="section-header">
            <div className="section-tag">TRANSPORT PROTOCOLS</div>
            <h2 className="section-title">Three transfer paths. Used based on what&apos;s available.</h2>
            <p className="section-description">
              Zap selects the most direct available route: local network discovery first,
              falling back to Firebase-signaled WebRTC for cross-network transfers.
            </p>
          </div>
          <TransportTabs />
        </div>
      </section>

      {/* 4. Architecture Comparison */}
      <section className="section" id="architecture">
        <div className="container">
          <div className="section-header">
            <div className="section-tag">ARCHITECTURE COMPARISON</div>
            <h2 className="section-title">P2P vs. cloud upload vs. platform-locked transfer.</h2>
            <p className="section-description">
              Routing files through a server introduces upload latency, bandwidth limits,
              and privacy exposure. Zap eliminates the server from the data path entirely.
            </p>
          </div>
          <ArchitectureMatrix />
        </div>
      </section>

      {/* 5. Capabilities */}
      <section className="section" id="capabilities">
        <div className="container">
          <div className="section-header">
            <div className="section-tag">CORE CAPABILITIES</div>
            <h2 className="section-title">What the transfer engine actually does.</h2>
            <p className="section-description">
              Built with Flutter, Riverpod, and Drift SQLite. These are the capabilities
              that exist in the codebase today.
            </p>
          </div>
          <CapabilitiesGrid />
        </div>
      </section>

      {/* 6. Security */}
      <section className="section section--security" id="security">
        <div className="container">
          <div className="security-card">
            <div className="section-tag">SECURITY &amp; PRIVACY</div>
            <h2 className="section-title">Cryptographic design, documented in the repo.</h2>
            <div className="security-details-grid">
              <div className="security-item">
                <strong>End-to-End Encryption</strong>
                <p>
                  Nearby transfers use X25519 identity keys with AES-256-GCM chunk
                  encryption and unique per-session nonces. Remote transfers use
                  DTLS 1.3 over WebRTC data channels.
                </p>
              </div>
              <div className="security-item">
                <strong>In-Flight SHA-256 Integrity</strong>
                <p>
                  Every file is hashed as it streams. The receiver cross-verifies
                  the digest before writing to disk. Truncated or corrupted chunks
                  are detected and retried.
                </p>
              </div>
              <div className="security-item">
                <strong>Account &amp; Data Deletion</strong>
                <p>
                  Account profiles, friend connections, and signaling metadata are
                  permanently deleted via a Cloud Function invoked from within the app.
                  Transfer history lives only on your device.
                </p>
              </div>
              <div className="security-item">
                <strong>Minimal Permissions</strong>
                <p>
                  Uses Android 13+ photo picker APIs. Local network access is
                  scoped strictly to NSD discovery. No broad storage permission
                  is requested on Android 10+.
                </p>
              </div>
            </div>

            <div className="security-action-row">
              <Link href="/privacy" className="button button--secondary">
                Privacy Policy
              </Link>
              <Link
                href="https://github.com/ChromaBeast/Zap/blob/main/docs/security_audit_nearby_transport.md"
                target="_blank"
                rel="noreferrer"
                className="button button--tertiary"
              >
                Nearby Security Audit (docs/) ↗
              </Link>
            </div>
          </div>
        </div>
      </section>

      {/* 7. Get the App */}
      <section className="section section--download" id="download">
        <div className="container">
          <div className="download-panel">
            <div className="download-panel__info">
              <h2>Get Zap</h2>
              <p>
                Android and Windows builds are distributed via GitHub. Install on
                both devices to send files across the room or across networks.
              </p>
              <div className="platform-badges">
                <span className="platform-badge">Android 9.0+ (minSdk 28)</span>
                <span className="platform-badge">Windows 10 / 11 (x64)</span>
                <span className="platform-badge">Flutter 3.44</span>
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
                href="mailto:hello@sheershjaiswal.in?subject=Zap"
                className="button button--tertiary"
              >
                Contact
              </Link>
            </div>
          </div>
        </div>
      </section>
    </main>
  );
}
