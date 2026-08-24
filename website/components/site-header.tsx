import Link from "next/link";

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="site-header__inner">
        <Link href="/" className="brand-lockup" aria-label="Zap home">
          <span className="brand-dot" />
          <strong className="brand-name">Zap</strong>
        </Link>

        <nav className="site-nav" aria-label="Primary">
          <Link href="/#features">Features</Link>
          <Link href="/#how-it-works">How it works</Link>
          <Link href="/#platforms">Platforms</Link>
          <Link href="/privacy">Privacy</Link>
        </nav>

        <div className="site-header__actions">
          <Link
            href="https://github.com/ChromaBeast/Zap"
            target="_blank"
            rel="noreferrer"
            className="btn-header"
          >
            GitHub ↗
          </Link>
        </div>
      </div>
    </header>
  );
}
