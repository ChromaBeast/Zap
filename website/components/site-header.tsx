import Image from "next/image";
import Link from "next/link";
import { LinkButton } from "@/components/link-button";
import { MobileNav } from "@/components/mobile-nav";
import { navLinks } from "@/lib/nav";

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="container header-inner">
        <Link href="/" className="brand" aria-label="Zap home">
          <Image src="/zap-mark.png" alt="" width={30} height={30} />
          <span>Zap</span>
        </Link>
        <nav aria-label="Primary" className="nav">
          {navLinks.map((link) => (
            <Link key={link.href} href={link.href}>
              {link.label}
            </Link>
          ))}
        </nav>
        <div className="header-actions">
          <LinkButton href="/#download" small>
            Download
          </LinkButton>
          <MobileNav />
        </div>
      </div>
    </header>
  );
}
