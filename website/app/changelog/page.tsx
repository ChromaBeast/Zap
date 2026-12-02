import type { Metadata } from "next";
import Link from "next/link";
import { links } from "@/app/content";
import { changelog } from "./entries";

export const metadata: Metadata = {
  title: "Changelog · Zap",
  description: "What changed in each Zap release for Android, Windows and macOS.",
  alternates: { canonical: "/changelog" },
};

const releaseTag = (version: string) =>
  `https://github.com/ChromaBeast/Zap/releases/tag/v${version}`;

function formatDate(date: string) {
  return new Date(`${date}T00:00:00Z`).toLocaleDateString("en-US", {
    year: "numeric",
    month: "short",
    day: "numeric",
    timeZone: "UTC",
  });
}

export default function ChangelogPage() {
  return (
    <main className="changelog-page">
      <section className="changelog-hero">
        <div className="changelog-hero-inner">
          <p className="label">Changelog</p>
          <h1 className="changelog-title">What&apos;s new in Zap</h1>
          <p className="changelog-lead">
            Every release, newest first. Android updates arrive through Google
            Play; Windows and macOS builds are on GitHub Releases and update
            themselves from Settings.
          </p>
          <div className="changelog-actions">
            <Link href="/#download" className="btn-privacy-action">
              Download Zap
            </Link>
            <a
              href={links.releases}
              target="_blank"
              rel="noopener noreferrer"
              className="btn-privacy-action"
            >
              GitHub Releases
            </a>
          </div>
        </div>
      </section>

      <section className="changelog-body" aria-label="Releases">
        <ol className="changelog-list">
          {changelog.map((entry) => (
            <li key={entry.version} className="changelog-entry" id={`v${entry.version}`}>
              <div className="changelog-entry-meta">
                <h2 className="changelog-version">
                  <a href={`#v${entry.version}`}>{entry.version}</a>
                </h2>
                <time className="changelog-date" dateTime={entry.date}>
                  {formatDate(entry.date)}
                </time>
                {entry.desktop && (
                  <a
                    className="changelog-desktop-link"
                    href={releaseTag(entry.version)}
                    target="_blank"
                    rel="noopener noreferrer"
                  >
                    Desktop downloads
                  </a>
                )}
              </div>
              <ul className="changelog-notes">
                {entry.notes.map((note) => (
                  <li key={note}>{note}</li>
                ))}
              </ul>
            </li>
          ))}
        </ol>
      </section>
    </main>
  );
}
