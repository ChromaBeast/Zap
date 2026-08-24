import Link from "next/link";

const navItems = [
  { href: "/#transports", label: "Transports" },
  { href: "/#architecture", label: "Architecture" },
  { href: "/#capabilities", label: "Capabilities" },
  { href: "/#security", label: "Security" },
  { href: "/privacy", label: "Privacy" },
];

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="site-header__inner">
        <Link href="/" className="brand-lockup" aria-label="Zap home">
          <span className="brand-lockup__mark" />
          <span className="brand-lockup__text">
            <strong>Zap</strong>
            <span className="brand-version">v2.0.0</span>
          </span>
        </Link>

        <nav className="site-nav" aria-label="Primary">
          {navItems.map((item) => (
            <Link key={item.href} href={item.href}>
              {item.label}
            </Link>
          ))}
        </nav>

        <div className="site-header__actions">
          <Link
            href="https://github.com/ChromaBeast/Zap"
            target="_blank"
            rel="noreferrer"
            className="site-header__btn"
          >
            GitHub ↗
          </Link>
        </div>
      </div>
    </header>
  );
}
