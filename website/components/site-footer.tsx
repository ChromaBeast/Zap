import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="site-footer__inner">
        <div className="site-footer__brand">
          <div className="footer-brand-title">
            <span className="brand-dot" />
            <strong>Zap</strong>
          </div>
          <p className="footer-desc">
            Direct, fast, and private file transfer between Android and Windows.
          </p>
          <p className="footer-copy">
            © {new Date().getFullYear()} Sheersh Jaiswal · Open source under MIT
          </p>
        </div>

        <div className="site-footer__links">
          <div className="footer-group">
            <span className="footer-title">App</span>
            <Link href="/#features">Features</Link>
            <Link href="/#how-it-works">How it works</Link>
            <Link href="/#platforms">Platforms</Link>
          </div>

          <div className="footer-group">
            <span className="footer-title">Resources</span>
            <Link href="https://github.com/ChromaBeast/Zap" target="_blank" rel="noreferrer">
              GitHub ↗
            </Link>
            <Link href="https://github.com/ChromaBeast/Zap/releases" target="_blank" rel="noreferrer">
              Releases ↗
            </Link>
            <Link href="/privacy">Privacy Policy</Link>
          </div>

          <div className="footer-group">
            <span className="footer-title">Contact</span>
            <Link href="mailto:hello@sheershjaiswal.in">hello@sheershjaiswal.in</Link>
          </div>
        </div>
      </div>
    </footer>
  );
}
