import Link from "next/link";
import { links } from "@/app/content";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="container footer-inner">
        <p>
          <strong>Zap</strong> &middot; Direct file transfer for Windows, macOS
          and Android.
        </p>
        <nav aria-label="Footer">
          <Link href="/changelog">Changelog</Link>
          <Link href={links.releases} target="_blank" rel="noopener noreferrer">Releases</Link>
          <Link href={links.issues} target="_blank" rel="noopener noreferrer">Report an issue</Link>
          <Link href="/privacy">Privacy</Link>
          <Link href="/delete-account">Delete Account</Link>
          <Link href={links.email}>Contact</Link>
        </nav>
      </div>
    </footer>
  );
}
