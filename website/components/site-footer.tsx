import Link from "next/link";
import { links } from "@/app/content";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="container footer-inner">
        <p>
          <strong>Zap</strong> &middot; Direct file transfer for Android and
          Windows. MIT licensed.
        </p>
        <nav aria-label="Footer">
          <Link href={links.repo} target="_blank" rel="noopener noreferrer">GitHub</Link>
          <Link href={links.issues} target="_blank" rel="noopener noreferrer">Report an issue</Link>
          <Link href="/privacy">Privacy</Link>
          <Link href={links.email}>Contact</Link>
        </nav>
      </div>
    </footer>
  );
}
