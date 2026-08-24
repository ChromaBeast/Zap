import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="site-footer-root">
      <div className="site-container">
        {/* Top Link Columns */}
        <div className="footer-links-grid">
          <div className="footer-brand-col">
            <div className="footer-brand-header">
              <span className="brand-dot-pulse" />
              <span className="footer-brand-title">ZAP FILE TRANSFER</span>
            </div>
            <p className="footer-brand-desc">
              Open-source, direct device-to-device file transfer engine for Android and Windows. Zero cloud servers, 100% private.
            </p>
            <div className="footer-links-row">
              <Link
                href="https://github.com/ChromaBeast/Zap"
                target="_blank"
                rel="noreferrer"
                className="footer-sub-link"
              >
                GitHub Repository ↗
              </Link>
              <span className="footer-dot-sep">·</span>
              <Link
                href="https://github.com/ChromaBeast/Zap/issues"
                target="_blank"
                rel="noreferrer"
                className="footer-sub-link"
              >
                Report an Issue ↗
              </Link>
            </div>
          </div>

          <div className="footer-nav-col">
            <div className="footer-col-heading">Navigation</div>
            <ul className="footer-links-list">
              <li>
                <Link href="#overview">Overview</Link>
              </li>
              <li>
                <Link href="#modes">Transfer Routes</Link>
              </li>
              <li>
                <Link href="#how-it-works">How It Works</Link>
              </li>
              <li>
                <Link href="#features">Security Specs</Link>
              </li>
            </ul>
          </div>

          <div className="footer-nav-col">
            <div className="footer-col-heading">Downloads &amp; Legal</div>
            <ul className="footer-links-list">
              <li>
                <Link
                  href="https://github.com/ChromaBeast/Zap/releases"
                  target="_blank"
                  rel="noreferrer"
                >
                  Android APK ↗
                </Link>
              </li>
              <li>
                <Link
                  href="https://github.com/ChromaBeast/Zap/releases"
                  target="_blank"
                  rel="noreferrer"
                >
                  Windows Installer ↗
                </Link>
              </li>
              <li>
                <Link href="/privacy">Privacy Policy</Link>
              </li>
            </ul>
          </div>
        </div>

        {/* Mega Typographic Wordmark */}
        <div className="footer-wordmark-wrapper" aria-hidden="true">
          <span className="footer-mega-wordmark">ZAP</span>
        </div>

        {/* Bottom copyright */}
        <div className="footer-bottom-row">
          <span>© {new Date().getFullYear()} ChromaBeast · Open Source MIT License</span>
          <span>Fast · Private · Device-to-Device</span>
        </div>
      </div>
    </footer>
  );
}
