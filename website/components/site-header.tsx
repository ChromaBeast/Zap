import Link from "next/link";

const navItems = [
  { href: "/#simulator", label: "Simulator" },
  { href: "/#modes", label: "Transports" },
  { href: "/#features", label: "Capabilities" },
  { href: "/#faq", label: "FAQ" },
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
            <span>P2P File Transfer</span>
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
          href="mailto:hello@sheershjaiswal.in?subject=Zap%20App%20Inquiry"
          className="site-header__cta"
        >
          Contact
        </Link>
      </div>
    </header>
  );
}
