import Link from "next/link";

export function DownloadCta() {
  return (
    <section id="download" className="section-dark download-section">
      <div className="site-container-narrow">
        <span className="dashed-badge">● Ready to Transfer</span>

        <h2 className="download-headline">
          Move files without limits. <br />
          <span className="text-yellow-accent">Download Zap today.</span>
        </h2>

        <p className="download-subtitle">
          Direct P2P file transfers for Android 9.0+ and Windows 10/11. No registration, no ads, completely open source.
        </p>

        {/* Download Buttons */}
        <div className="download-btn-group">
          <Link
            href="https://github.com/ChromaBeast/Zap/releases"
            target="_blank"
            rel="noreferrer"
            className="btn-download-primary"
          >
            <span>📱 Download Android APK</span>
            <span className="arrow-icon">↗</span>
          </Link>

          <Link
            href="https://github.com/ChromaBeast/Zap/releases"
            target="_blank"
            rel="noreferrer"
            className="btn-download-secondary"
          >
            <span>💻 Download Windows x64</span>
            <span className="arrow-icon">↗</span>
          </Link>
        </div>

        <div className="download-perks-row">
          <span>✓ Zero Cloud Uploads</span>
          <span>✓ Open Source (MIT)</span>
          <span>✓ SHA-256 Bit-Exact</span>
        </div>
      </div>
    </section>
  );
}
