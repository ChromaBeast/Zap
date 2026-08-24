import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="site-footer__inner">
        <div className="site-footer__left">
          <div className="footer-brand">
            <span className="brand-lockup__mark" />
            <strong>Zap</strong>
          </div>
          <p className="site-footer__desc">
            Direct peer-to-peer file transfer engine for Android &amp; Windows.
            Zero cloud file storage.
          </p>
          <p className="site-footer__copy">
            © {new Date().getFullYear()} Sheersh Jaiswal. Open-source under MIT License.
          </p>
        </div>

        <div className="site-footer__columns">
          <div className="footer-col">
            <span className="footer-heading">Transports</span>
            <Link href="/#transports">Offline Nearby</Link>
            <Link href="/#transports">Remote WebRTC</Link>
            <Link href="/#transports">Friend Sessions</Link>
          </div>

          <div className="footer-col">
            <span className="footer-heading">Resources</span>
            <Link href="https://github.com/ChromaBeast/Zap" target="_blank" rel="noreferrer">
              GitHub Repository ↗
            </Link>
            <Link href="https://github.com/ChromaBeast/Zap/releases" target="_blank" rel="noreferrer">
              Releases &amp; Binaries ↗
            </Link>
            <Link href="/privacy">Privacy Policy</Link>
            <Link href="/privacy.md">Raw Markdown Policy</Link>
          </div>

          <div className="footer-col">
            <span className="footer-heading">Developer</span>
            <Link href="mailto:hello@sheershjaiswal.in">hello@sheershjaiswal.in</Link>
            <Link href="https://github.com/ChromaBeast" target="_blank" rel="noreferrer">
              GitHub Profile ↗
            </Link>
          </div>
        </div>
      </div>
    </footer>
  );
}
