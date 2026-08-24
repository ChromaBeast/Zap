import Link from "next/link";

export function SiteHeader() {
  return (
    <header className="fixed top-4 left-0 right-0 z-50 flex justify-center px-4 pointer-events-none">
      <div className="pill-navbar pointer-events-auto flex items-center justify-between gap-6 sm:gap-8 px-5 py-2.5 rounded-full bg-[#111116]/90 border border-white/10 backdrop-blur-md shadow-2xl shadow-black/50 text-sm">
        {/* Brand */}
        <Link href="/" className="flex items-center gap-2 font-bold tracking-wider uppercase text-white hover:text-[#00d4ff] transition-colors">
          <span className="w-2.5 h-2.5 rounded-full bg-[#f7c900] shadow-[0_0_10px_#f7c900]" />
          <span>ZAP</span>
        </Link>

        {/* Nav Links */}
        <nav className="hidden md:flex items-center gap-6 text-xs uppercase tracking-widest text-neutral-400 font-medium">
          <Link href="#overview" className="hover:text-white transition-colors">
            Overview
          </Link>
          <Link href="#modes" className="hover:text-white transition-colors">
            Routes
          </Link>
          <Link href="#how-it-works" className="hover:text-white transition-colors">
            How It Works
          </Link>
          <Link href="#features" className="hover:text-white transition-colors">
            Security
          </Link>
        </nav>

        {/* Action Button */}
        <div className="flex items-center gap-2">
          <Link
            href="https://github.com/ChromaBeast/Zap/releases"
            target="_blank"
            rel="noreferrer"
            className="flex items-center gap-1.5 px-3.5 py-1.5 rounded-full bg-[#f7c900] text-black font-semibold text-xs uppercase tracking-wider hover:bg-white hover:scale-105 transition-all"
          >
            <span>Get App</span>
            <span className="text-[10px]">↗</span>
          </Link>
        </div>
      </div>
    </header>
  );
}
