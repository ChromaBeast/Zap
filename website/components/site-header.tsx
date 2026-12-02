import Image from "next/image";
import Link from "next/link";
import { LinkButton } from "@/components/link-button";

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="container header-inner">
        <Link href="/" className="brand" aria-label="Zap home">
          <Image src="/zap-mark.png" alt="" width={30} height={30} />
          <span>Zap</span>
        </Link>
        <nav aria-label="Primary" className="nav">
          <Link href="/#routes">Routes</Link>
          <Link href="/#app">App</Link>
          <Link href="/#security">Security</Link>
          <Link href="/#alpha">Alpha</Link>
          <Link href="/changelog">Changelog</Link>
          <Link href="/privacy">Privacy</Link>
        </nav>
        <LinkButton href="/#download" small>
          Download
        </LinkButton>
      </div>
    </header>
  );
}
