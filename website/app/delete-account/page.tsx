import Link from "next/link";
import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Account & Data Deletion — Zap",
  description:
    "Request deletion of your Zap account (com.sheersh.zap) and associated data in compliance with Google Play Store policies.",
};

const mailtoUrl =
  "mailto:hello@sheershjaiswal.in?subject=" +
  encodeURIComponent("[Zap Account Deletion Request] com.sheersh.zap") +
  "&body=" +
  encodeURIComponent(
    "Hello Zap Support,\n\nPlease delete my Zap account and all associated personal and cloud data.\n\nRegistered Email Address: [Insert your email here]\n\nI understand this action is permanent and cannot be undone.\n\nThank you."
  );

const commitments = [
  "Immediate server-side removal of user profile & friends.",
  "Deletion of discovery sessions & connection logs.",
  "Email deletion requests processed within 30 days.",
  "Transferred files are stored on your device only.",
];

export default function DeleteAccountPage() {
  return (
    <main className="privacy-page-root">
      <section className="privacy-hero-section">
        <div className="privacy-hero-content">
          <div className="privacy-page-tag">User Data & Rights</div>
          <h1 className="privacy-hero-title">
            Request Account & Data Deletion
          </h1>
          <p className="privacy-meta-text">
            App: Zap &middot; Package: com.sheersh.zap &middot; Google Play Compliant
          </p>
          <p className="privacy-lead-text">
            Your data belongs to you. Zap provides in-app and web-based methods to permanently delete your account, authentication credentials, and server-side profile data.
          </p>
          <div className="privacy-actions-row">
            <Link href="/" className="btn-privacy-action">Back to home</Link>
            <Link href="/privacy" className="btn-privacy-action">Privacy Policy</Link>
            <a href={mailtoUrl} className="btn-privacy-action">Send Deletion Email</a>
          </div>
        </div>
      </section>

      <section className="privacy-body-section">
        <div className="privacy-layout-grid">
          <aside className="privacy-sidebar-card">
            <h2 className="privacy-sidebar-title">Summary of Deletion Policy</h2>
            <ul className="privacy-commitments-list">
              {commitments.map((item, idx) => (
                <li key={idx} className="privacy-commitment-item">
                  <span className="commitment-check" aria-hidden="true">+</span>
                  <span>{item}</span>
                </li>
              ))}
            </ul>
          </aside>

          <div className="privacy-articles-stack">
            <article className="privacy-article-card">
              <h3 className="privacy-article-title">Method 1: In-App Account Deletion (Instant)</h3>
              <p className="privacy-article-body">
                You can delete your account directly from inside the Zap app:
              </p>
              <ul className="my-2 space-y-1.5 pl-5 text-sm text-[var(--text-secondary)] list-disc">
                <li>1. Open the <strong>Zap</strong> app on your device.</li>
                <li>2. Navigate to <strong>Profile &gt; Account &amp; Data &gt; Delete Account</strong>.</li>
                <li>3. Confirm the deletion prompt.</li>
                <li>4. Your profile, friend connections, discovery metadata, and Firebase authentication credentials will be erased immediately.</li>
              </ul>
            </article>

            <article className="privacy-article-card">
              <h3 className="privacy-article-title">Method 2: Request Deletion via Email</h3>
              <p className="privacy-article-body">
                If you no longer have the app installed, send an email request to our privacy team:
              </p>
              <div className="mt-3 p-4 rounded-lg border border-[var(--border-subtle)] bg-[var(--bg-card)] text-sm">
                <p>Email: <a href={mailtoUrl} className="privacy-contact-link font-semibold">hello@sheershjaiswal.in</a></p>
                <p className="mt-1 text-xs text-[var(--text-secondary)]">Subject: <code>[Zap Account Deletion Request] com.sheersh.zap</code></p>
                <p className="mt-1 text-xs text-[var(--text-secondary)]">Required Info: The registered email address associated with your Zap account.</p>
                <p className="mt-2 text-xs text-[var(--text-secondary)]">Processing Timeline: Completed within <strong>30 calendar days</strong>.</p>
              </div>
            </article>

            <article className="privacy-article-card">
              <h3 className="privacy-article-title">What Data Is Deleted vs Retained?</h3>
              <p className="privacy-article-body">
                <strong>Data Deleted:</strong> Your Firebase Auth profile, user UID, display name, friend list, transfer pairing requests, and alpha tester records are permanently removed from the cloud database.<br /><br />
                <strong>Transferred Files & Local Data:</strong> Files transferred through Zap stream peer-to-peer and are never stored on Zap servers. Any files you received reside on your device file system and can be deleted directly in your file manager.
              </p>
            </article>
          </div>
        </div>
      </section>
    </main>
  );
}
