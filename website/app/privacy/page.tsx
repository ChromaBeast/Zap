import Link from "next/link";

const sections = [
  {
    title: "1. Core Principles — Zero Server-Side File Storage",
    body:
      "Zap is built around direct peer-to-peer transfers. Your files travel between sender and receiver devices over local Wi-Fi, personal hotspot, or WebRTC data channels. Transferred files are never stored, cached, indexed, or inspected on our servers or any cloud storage.",
  },
  {
    title: "2. What We Process",
    body:
      "We process only what's needed to operate the app: your email and Firebase Auth UID for sign-in; your display name, avatar, and device ID for contact discovery; and short-lived WebRTC signaling data (SDP/ICE candidates) to negotiate a direct connection. Transfer history is kept only on your local device.",
  },
  {
    title: "3. Cryptographic Security",
    body:
      "Nearby and local transfers are encrypted with AES-256-GCM using ephemeral X25519 ECDH key exchange with unique per-chunk nonces. Remote transfers use DTLS/SRTP over WebRTC with optional TURN relay. Every transfer is integrity-validated end-to-end with SHA-256 checksums.",
  },
  {
    title: "4. Device Permissions",
    body:
      "Camera access is used only to scan recipient QR pairing codes — not for photos or recording. Storage and media access are scoped to file picking and saving incoming files. Local network access enables NSD-based device discovery over UDP multicast. Notification permission is used solely to show transfer progress in the foreground service.",
  },
  {
    title: "5. Firebase Sub-processors",
    body:
      "We use Google Firebase for Authentication, Firestore, Realtime Database, Cloud Functions, Cloud Messaging (FCM), and Crashlytics. Firebase STUN/TURN relays are used for NAT traversal only — relay servers cannot decrypt file payloads. See Google's Privacy Policy for their data practices.",
  },
  {
    title: "6. Data Retention and Deletion",
    body:
      "You can permanently delete your account and all server-side data at any time via Profile → Account & Data → Delete Account. This invokes a Cloud Function that removes your auth profile, Firestore records, and RTDB presence entries. Local transfer history can be cleared in settings or by uninstalling the app.",
  },
  {
    title: "7. Your Rights (GDPR & CCPA)",
    body:
      "You have the right to access, correct, export, or delete your data, and to revoke any app permission through your device's OS settings at any time.",
  },
  {
    title: "8. Children's Privacy",
    body:
      "Zap is not directed to children under 13 (or under 16 in the EEA). We do not knowingly collect personal information from minors.",
  },
];

const commitments = [
  "Files go directly device-to-device. Zero server storage.",
  "AES-256-GCM encryption with X25519 key exchange on every nearby transfer.",
  "Camera permission used only for QR pairing — never for photos.",
  "Local network discovery with no tracking or analytics.",
  "One-tap full account and data deletion from within the app.",
  "Transfer history stored only on your own device.",
];

export default function PrivacyPage() {
  return (
    <main className="privacy-page-root">
      {/* Privacy Hero Header */}
      <section className="privacy-hero-section">
        <div className="privacy-hero-content">
          <div className="privacy-page-tag">● Privacy Policy &amp; Security</div>
          <h1 className="privacy-hero-title">
            Zap uses permissions to move your files — not to collect your data.
          </h1>
          <p className="privacy-meta-text">
            Last updated: August 2026 · App version 1.0.28 · Android &amp; Windows
          </p>
          <p className="privacy-lead-text">
            Files you transfer in Zap never touch our servers. The app needs
            network and storage access to do its job — this page explains exactly
            what that means.
          </p>
          <div className="privacy-actions-row">
            <Link href="/" className="btn-privacy-action">
              ← Back to Home
            </Link>
            <Link
              href="https://github.com/ChromaBeast/Zap"
              target="_blank"
              rel="noreferrer"
              className="btn-privacy-action"
            >
              GitHub Source ↗
            </Link>
          </div>
        </div>
      </section>

      {/* Main Content Layout */}
      <section className="privacy-body-section">
        <div className="privacy-layout-grid">
          {/* Sticky Sidebar */}
          <aside className="privacy-sidebar-card">
            <h2 className="privacy-sidebar-title">Core Commitments</h2>
            <ul className="privacy-commitments-list">
              {commitments.map((item, idx) => (
                <li key={idx} className="privacy-commitment-item">
                  <span className="commitment-check">✓</span>
                  <span>{item}</span>
                </li>
              ))}
            </ul>
          </aside>

          {/* Detailed Policy Sections Stack */}
          <div className="privacy-articles-stack">
            {sections.map((section, idx) => (
              <article key={idx} className="privacy-article-card">
                <h3 className="privacy-article-title">{section.title}</h3>
                <p className="privacy-article-body">{section.body}</p>
              </article>
            ))}

            <article className="privacy-article-card">
              <h3 className="privacy-article-title">Contact &amp; Data Inquiries</h3>
              <p className="privacy-article-body">
                For privacy questions, data requests, or security audits, contact{" "}
                <Link href="mailto:hello@sheershjaiswal.in" className="privacy-contact-link">
                  hello@sheershjaiswal.in
                </Link>
                .
              </p>
            </article>
          </div>
        </div>
      </section>
    </main>
  );
}
