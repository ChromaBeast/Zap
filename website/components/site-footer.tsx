import Link from "next/link";
import { links } from "@/app/content";
import { Tbd } from "@/components/tbd";
import { OPERATOR, OPERATOR_PLACE } from "@/lib/legal";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="container footer-inner">
        <div>
          <p>
            <strong>Zap</strong>, direct file transfer for Windows, macOS
            and Android.
          </p>
          <p className="footer-legal-line">
            Operated by {OPERATOR}, {OPERATOR_PLACE}.{" "}
            Individual developer, not a registered business. <Tbd what="postal address" />
          </p>
        </div>
        <nav aria-label="Footer">
          <Link href="/about">About</Link>
          <Link href="/changelog">Changelog</Link>
          <Link href={links.releases} target="_blank" rel="noopener noreferrer">Releases</Link>
          <Link href={links.issues} target="_blank" rel="noopener noreferrer">Report an issue</Link>
          <Link href="/privacy">Privacy</Link>
          <Link href="/terms">Terms</Link>
          <Link href="/delete-account">Delete Account</Link>
          <Link href="/grievance">Grievance Officer</Link>
          <Link href="/contact">Contact</Link>
        </nav>
      </div>
    </footer>
  );
}
