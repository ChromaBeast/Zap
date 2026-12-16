import type { Metadata } from "next";
import { pageMetadata } from "@/lib/seo";
import Link from "next/link";
import { PRIVACY_UPDATED_ISO, PRIVACY_UPDATED_LABEL } from "@/lib/legal";

export const metadata: Metadata = pageMetadata(
  "/privacy",
  "Privacy policy",
  "What Zap stores, which Google cloud services it uses, and how files move directly between devices.",
);

const intro =
  "Zap processes the information needed to provide accounts, discovery, notifications, and peer-to-peer transfers. Zap is built and run by Sheersh Jaiswal, New Delhi, India, who is the data fiduciary for the data described here. No separate company is named.";

const sections = [
  {
    title: "1. Account and profile data",
    body:
      "When you create an account, Zap processes your email address, account identifier, and profile or display information you provide. Friend, blocking, request, device, and session data may be processed for sharing and discovery.",
  },
  {
    title: "2. Cloud services",
    body:
      "Zap runs on Google Firebase, a cloud platform provided by Google. Firebase provides sign-in and account management, storage for profiles, friends, requests, discovery and connection setup, server operations such as account deletion and alpha tester signup, push notifications, and crash reporting. Crash reports may include diagnostic information, device or app information, identifiers, and event metadata.",
  },
  {
    title: "3. Transfers and files",
    body:
      "Files travel directly between devices, over the internet using WebRTC (whose data channels are encrypted with DTLS) or over a nearby local connection. If a network blocks direct connections, an encrypted relay can carry the connection; relay servers cannot read file contents. Zap does not intentionally upload file contents to its servers. To set up a transfer and, when used, a relay, Zap processes file names, sizes, peer and device identifiers, network addresses, transfer requests, status, timestamps, and related metadata. Transfer history and received files may remain on your device until you remove them.",
  },
  {
    title: "4. Permissions and local storage",
    body:
      "Depending on the feature and device, Zap may request photo, video, audio, storage, camera, location, and notification permissions for file selection, QR scanning, nearby discovery, and notifications. Zap stores app data locally, including transfer history, settings, notices, and temporary transfer state. Permissions are controlled in your operating-system settings.",
  },
  {
    title: "5. Retention, deletion, and security",
    body:
      "Account and operational data is retained as needed to provide Zap and meet applicable obligations; periods vary by data type and service. In the app, open Profile > Account & Data > Delete account to delete your account and request deletion of associated server-side profile, friend, request, and known transfer data. This does not automatically remove device-local files or history, peer-held copies, backups, or data retained for security, legal, or fraud-prevention purposes. Zap uses authenticated access, encrypted transfer paths, and other appropriate controls, but no method is completely secure.",
  },
  {
    title: "6. Alpha tester signup",
    body:
      "If you request access to the Google Play alpha on this website, we store the email address you enter so it can be added to the tester group. It is used only for that purpose. To have it removed, email the address below.",
  },
  {
    title: "7. Service providers",
    body:
      "Google Firebase (provided by Google) is the service provider that processes account, discovery, notification, crash-report, and alpha signup data on Zap's behalf. Google has its own terms and privacy documentation.",
  },
  {
    title: "8. Your rights and consent",
    body:
      "Under the Digital Personal Data Protection Act, 2023 you may ask what personal data we hold about you, ask us to correct or erase it, withdraw consent at any time, and nominate someone to exercise these rights for you. Where we rely on your consent, such as when you request alpha access with the consent box on this website, withdrawing it does not affect anything done before. You can delete your account in the app or on the account deletion page.",
  },
  {
    title: "9. Children",
    body:
      "Zap is not directed at children. The DPDP Act treats anyone under 18 as a child, and we do not knowingly process the personal data of children. If you believe a child has an account, tell us and we will delete it.",
  },
  {
    title: "10. Cookies on this website",
    body:
      "This website sets no cookies and loads no analytics, advertising or social scripts, so there is no cookie banner to accept or reject. The Android and desktop apps store data on the device as described in section 4.",
  },
  {
    title: "11. Policy updates",
    body:
      "If this policy changes, the updated version will be published here with a new date.",
  },
];

const commitments = [
  "Files travel directly between devices. If a network blocks direct connections, an encrypted relay can carry the connection; relay servers cannot read file contents.",
  "Nearby transfers are encrypted with X25519 key exchange and AES-GCM; remote WebRTC data channels use DTLS.",
  "Camera access is used for QR pairing.",
  "Transfer history is stored on your own device.",
  "You can delete your account from inside the app.",
];

export default function PrivacyPage() {
  return (
    <main id="main" tabIndex={-1} className="privacy-page-root">
      {/* Privacy Hero Header */}
      <section className="privacy-hero-section">
        <div className="privacy-hero-content">
          <div className="privacy-page-tag">Privacy policy</div>
          <h1 className="privacy-hero-title">
            What Zap collects, and what it does not.
          </h1>
          <p className="privacy-meta-text">
            Last updated: <time dateTime={PRIVACY_UPDATED_ISO}>{PRIVACY_UPDATED_LABEL}</time>
          </p>
          <p className="privacy-lead-text">{intro}</p>
          <div className="privacy-actions-row">
            <Link href="/" className="btn-privacy-action">
              Back to home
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
                  <span className="commitment-check" aria-hidden="true">+</span>
                  <span>{item}</span>
                </li>
              ))}
            </ul>
          </aside>

          {/* Detailed Policy Sections Stack */}
          <div className="privacy-articles-stack">
            {sections.map((section, idx) => (
              <article key={idx} className="privacy-article-card">
                <h2 className="privacy-article-title">{section.title}</h2>
                <p className="privacy-article-body">{section.body}</p>
              </article>
            ))}

            <article className="privacy-article-card">
              <h2 className="privacy-article-title">12. Contact, complaints & Account Deletion</h2>
              <p className="privacy-article-body">
                For privacy questions or to request account deletion online, visit our{" "}
                <Link href="/delete-account" className="privacy-contact-link font-semibold">
                  Account Deletion Request Page
                </Link>{" "}
                or email{" "}
                <Link href="mailto:hello@sheershjaiswal.in" className="privacy-contact-link">
                  hello@sheershjaiswal.in
                </Link>
                . Complaints go to the{" "}
                <Link href="/grievance" className="privacy-contact-link">
                  Grievance Officer
                </Link>
                ; see also the{" "}
                <Link href="/terms" className="privacy-contact-link">
                  terms of use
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
