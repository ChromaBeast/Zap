import Link from "next/link";
import type { ReactNode } from "react";
import { LEGAL_UPDATED_ISO, LEGAL_UPDATED_LABEL } from "@/lib/legal";

export type LegalSection = { title: string; body: ReactNode };

/** Shared shell for the plain legal pages, using the privacy page's layout classes. */
export function LegalPage({
  tag,
  title,
  lead,
  sections,
}: {
  tag: string;
  title: string;
  lead?: ReactNode;
  sections: LegalSection[];
}) {
  return (
    <main id="main" tabIndex={-1} className="privacy-page-root">
      <section className="privacy-hero-section">
        <div className="privacy-hero-content">
          <div className="privacy-page-tag">{tag}</div>
          <h1 className="privacy-hero-title">{title}</h1>
          <p className="privacy-meta-text">
            Last updated: <time dateTime={LEGAL_UPDATED_ISO}>{LEGAL_UPDATED_LABEL}</time>
          </p>
          {lead ? <p className="privacy-lead-text">{lead}</p> : null}
          <div className="privacy-actions-row">
            <Link href="/" className="btn-privacy-action">
              Back to home
            </Link>
          </div>
        </div>
      </section>
      <section className="privacy-body-section">
        <div className="privacy-layout-grid legal-single">
          <div className="privacy-articles-stack">
            {sections.map((section) => (
              <article key={section.title} className="privacy-article-card">
                <h2 className="privacy-article-title">{section.title}</h2>
                <div className="privacy-article-body">{section.body}</div>
              </article>
            ))}
          </div>
        </div>
      </section>
    </main>
  );
}
