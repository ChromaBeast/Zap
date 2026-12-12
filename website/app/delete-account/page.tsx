import Link from "next/link";
import type { Metadata } from "next";
import { pageMetadata } from "@/lib/seo";

export const metadata: Metadata = pageMetadata(
  "/delete-account",
  "Delete your account and data",
  "Request deletion of your Zap account (com.sheersh.zap) and the data linked to it, as Google Play requires.",
);

const mailtoUrl =
  "mailto:hello@sheershjaiswal.in?subject=" +
  encodeURIComponent("[Zap Account Deletion Request] com.sheersh.zap") +
  "&body=" +
  encodeURIComponent(
    "Hello Zap Support,\n\nPlease delete my Zap account and all associated personal and cloud data.\n\nRegistered Email Address: [Insert your email here]\n\nI understand this action is permanent and cannot be undone.\n\nThank you."
  );

const commitments = [
  "In-app deletion is requested immediately; the server then removes your profile, friends, requests and known transfer data.",
  "Email deletion requests are completed within 30 calendar days.",
  "Files you received stay on your device until you delete them.",
];

export default function DeleteAccountPage() {
  return (
    <main id="main" tabIndex={-1} className="privacy-page-root">
      <section className="privacy-hero-section">
        <div className="privacy-hero-content">
          <div className="privacy-page-tag">User Data & Rights</div>
          <h1 className="privacy-hero-title">
            Request Account & Data Deletion
          </h1>
          <p className="privacy-meta-text">
            App: Zap, package com.sheersh.zap
          </p>
          <p className="privacy-lead-text">
            Your data belongs to you. Zap provides in-app and web-based methods to permanently delete your account and server-side profile data.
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
              <h2 className="privacy-article-title">Method 1: In-app account deletion (processed immediately)</h2>
              <p className="privacy-article-body">
                You can delete your account directly from inside the Zap app:
              </p>
              <ol className="my-2 space-y-1.5 pl-5 text-sm text-[var(--text-secondary)] list-decimal">
                <li>Open the <strong>Zap</strong> app on your device.</li>
                <li>Go to <strong>Profile &gt; Account &amp; Data &gt; Delete account</strong>.</li>
                <li>Confirm the deletion prompt.</li>
              </ol>
              <p className="privacy-article-body mt-2">
                The app sends the deletion request immediately. The server then removes your profile, friend connections, requests and known transfer data, and your Firebase Authentication account.
              </p>
            </article>

            <article className="privacy-article-card">
              <h2 className="privacy-article-title">Method 2: Request Deletion via Email</h2>
              <p className="privacy-article-body">
                If you no longer have the app installed, send an email request to our privacy team:
              </p>
              <div className="mt-3 p-4 rounded-lg border border-[var(--border-subtle)] bg-[var(--bg-card)] text-sm">
                <p>Email: <a href={mailtoUrl} className="privacy-contact-link font-semibold">hello@sheershjaiswal.in</a></p>
                <p className="mt-1 text-xs text-[var(--text-secondary)]">Subject: <code>[Zap Account Deletion Request] com.sheersh.zap</code></p>
                <p className="mt-1 text-xs text-[var(--text-secondary)]">Required Info: The registered email address associated with your Zap account.</p>
                <p className="mt-2 text-xs text-[var(--text-secondary)]">Processing timeline: email requests are completed within <strong>30 calendar days</strong>.</p>
              </div>
            </article>

            <article className="privacy-article-card">
              <h2 className="privacy-article-title">What is deleted and what is not</h2>
              <p className="privacy-article-body">
                <strong>Data deleted:</strong> Your Firebase Authentication account, user ID, display name, friend list, and transfer pairing requests are removed from Zap&apos;s Google Firebase backend. If you signed up for the Android alpha, email us to have that tester email removed.<br /><br />
                <strong>Transferred files and local data:</strong> Files travel directly between devices, or through an encrypted relay if a network blocks direct connections, and Zap does not intentionally upload file contents to its servers. Files you received are on your device and can be deleted in your file manager. See the <Link href="/privacy" className="privacy-contact-link">privacy policy</Link> for data that may be kept for security, legal, or fraud-prevention purposes.
              </p>
            </article>
          </div>
        </div>
      </section>
    </main>
  );
}
