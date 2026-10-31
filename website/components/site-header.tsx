import Image from "next/image";
import Link from "next/link";

export function SiteHeader() {
  return (
    <header className="site-header">
      <div className="container header-inner">
        <Link href="/" className="brand" aria-label="Zap home">
          <Image src="/zap-logo.png" alt="" width={28} height={28} />
          <span>Zap</span>
        </Link>
        <nav aria-label="Primary" className="nav">
          <Link href="/#routes">Routes</Link>
          <Link href="/#app">App</Link>
          <Link href="/#security">Security</Link>
          <Link href="/#alpha">Alpha</Link>
          <Link href="/privacy">Privacy</Link>
        </nav>
        <Link href="/#download" className="btn btn-small btn-primary">
          Download
        </Link>
      </div>
    </header>
  );
}
