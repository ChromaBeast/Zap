import Link from "next/link";

const navItems = [
  { href: "#modes", label: "Modes" },
  { href: "#features", label: "Features" },
  { href: "#demo", label: "How it works" },
  { href: "#trust", label: "Security" },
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
            <span>Direct file transfer</span>
          </span>
        </Link>

        <nav className="site-nav" aria-label="Primary">
          {navItems.map((item) => (
            <Link key={item.href} href={item.href}>
              {item.label}
            </Link>
          ))}
        </nav>

        <Link
          href="mailto:hello@sheershjaiswal.in?subject=Zap%20Website%20Demo"
          className="site-header__cta"
        >
          Request demo
        </Link>
      </div>
    </header>
  );
}
