import Link from "next/link";

const sections = [
  {
    title: "1. Core Principles & Zero-Knowledge Architecture",
    body:
      "Zap is built around direct peer-to-peer transfers. Your files travel straight between sender and receiver devices over local Wi-Fi, personal hotspot, or WebRTC data channels. Transferred files are never stored, cached, indexed, or inspected on our servers or any cloud storage.",
  },
  {
    title: "2. Information We Process",
    body:
      "We process only the minimum operational metadata necessary to run the app: your email and Firebase Auth UID for sign-in; your display name, avatar, and device ID for contact discovery; and ephemeral WebRTC signaling data (SDP/ICE) to establish connections. Transfer history is kept strictly on your local device.",
  },
  {
    title: "3. Cryptographic Security & Transport Protocols",
    body:
      "Nearby and local transfers are encrypted with AES-256-GCM using ephemeral X25519 ECDH key exchange with unique nonces. Remote transfers use DTLS/SRTP over WebRTC with optional TURN privacy relay. Every transfer is validated with end-to-end SHA-256 checksums to guarantee integrity.",
  },
  {
    title: "4. Device Permissions & Purpose",
    body:
      "Camera access is used solely to scan recipient pairing QR codes. Storage and media access are used to pick files and save incoming transfers. Local network and Wi-Fi access allow Network Service Discovery (NSD) and UDP multicast. Notifications display transfer progress in the foreground.",
  },
  {
    title: "5. Third-Party Sub-processors",
    body:
      "We rely on Google Firebase (Authentication, Cloud Firestore, Realtime Database, Cloud Functions, Cloud Messaging, and Crashlytics) for backend infrastructure and STUN/TURN relays for NAT traversal. Relays cannot decrypt your file payloads.",
  },
  {
    title: "6. Data Retention, Deletion, and User Control",
    body:
      "You can permanently delete your account and all associated server-side data anytime via Profile > Account & Data > Delete Account. Local history can be cleared instantly in settings or by uninstalling the application.",
  },
  {
    title: "7. User Rights (GDPR & CCPA)",
    body:
      "You have full rights to access, rectify, export, or erase your data, and to revoke device permissions at any time through your operating system settings.",
  },
  {
    title: "8. Children's Privacy",
    body:
      "Zap is not directed to children under 13 (or under 16 in the EEA). We do not knowingly collect personal information from children.",
  },
];

export default function PrivacyPage() {
  return (
    <main>
      <section className="section section--dark privacy-hero">
        <div className="container privacy-hero__inner">
          <p className="eyebrow">PRIVACY POLICY</p>
          <h1>Zap uses permissions to move files, not to turn your data into a product.</h1>
          <p className="hero__lede">
            Last updated: August 25, 2026 (Version 2.1.0). Zap is built around
            direct zero-knowledge transfers between devices. Shared files are
            never stored on our servers.
          </p>
          <div className="button-row">
            <Link href="/" className="button button--ghost button--light">
              Back to home
            </Link>
            <Link
              href="/privacy.md"
              target="_blank"
              className="button button--primary"
            >
              View Raw Markdown (.md)
            </Link>
          </div>
        </div>
      </section>

      <section className="section section--light">
        <div className="container privacy-layout">
          <article className="privacy-summary">
            <h2>Core Commitments</h2>
            <ul>
              <li>Direct P2P transfers; zero server-side file storage.</li>
              <li>AES-256-GCM and X25519 cryptographic security.</li>
              <li>Camera strictly for QR pairing; no recording.</li>
              <li>Local network discovery with zero tracking.</li>
              <li>One-tap in-app account and data deletion.</li>
            </ul>
          </article>

          <div className="privacy-sections">
            {sections.map((section) => (
              <article key={section.title} className="privacy-section-card">
                <h3>{section.title}</h3>
                <p>{section.body}</p>
              </article>
            ))}

            <article className="privacy-section-card">
              <h3>Contact & Data Inquiries</h3>
              <p>
                For privacy inquiries or account requests, contact{" "}
                <Link href="mailto:hello@sheershjaiswal.in">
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
