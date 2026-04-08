import Link from "next/link";

export function SiteFooter() {
  return (
    <footer className="site-footer">
      <div className="site-footer__inner">
        <div>
          <p className="site-footer__title">Zap</p>
          <p className="site-footer__copy">
            Direct transfer for your devices, trusted friends, and nearby peers.
          </p>
        </div>

        <div className="site-footer__links">
          <Link href="/">Home</Link>
          <Link href="/privacy">Privacy</Link>
          <Link href="mailto:hello@sheershjaiswal.in">hello@sheershjaiswal.in</Link>
        </div>
      </div>
    </footer>
  );
}
