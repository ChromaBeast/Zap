import Link from "next/link";

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="site-container header-inner">
        {/* Brand */}
        <Link href="/" className="brand-link" aria-label="Zap Home">
          <span className="brand-dot-pulse" />
          <strong className="brand-text">ZAP</strong>
        </Link>

        {/* Nav Links */}
        <nav className="nav-links" aria-label="Primary">
          <Link href="/#overview">Overview</Link>
          <Link href="/#modes">Routes</Link>
          <Link href="/#how-it-works">How It Works</Link>
          <Link href="/#features">Security</Link>
        </nav>

        {/* Action Button */}
        <div className="nav-action">
          <Link
            href="https://github.com/ChromaBeast/Zap/releases"
            target="_blank"
            rel="noreferrer"
            className="btn-header-action"
          >
            <span>Get App</span>
            <span className="arrow-icon">↗</span>
          </Link>
        </div>
      </div>
    </header>
  );
}
