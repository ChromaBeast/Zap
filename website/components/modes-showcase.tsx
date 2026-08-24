import { modes } from "@/app/content";

export function ModesShowcase() {
  return (
    <section id="modes" className="section-night modes-section">
      {/* Mega Background Typography */}
      <div className="mega-bg-text-wrapper" aria-hidden="true">
        <span className="mega-bg-text">TRANSFER ROUTES</span>
      </div>

      <div className="site-container relative-z">
        {/* Header with dashed badge */}
        <div className="section-head-center">
          <span className="dashed-badge">● 03 Transfer Paths</span>
          <h2 className="section-title">
            Connect anywhere. <br />
            <span className="text-yellow-accent">Even with zero internet.</span>
          </h2>
          <p className="section-desc-center">
            Zap intelligently picks the best route depending on your network conditions, physical proximity, and security requirements.
          </p>
        </div>

        {/* 3 Transfer Mode Cards */}
        <div className="modes-cards-grid">
          {modes.map((mode, idx) => (
            <div key={idx} className="mode-box-card">
              <div>
                <div className="mode-card-top">
                  <span className="mode-icon-badge">{mode.icon}</span>
                  <span className="mode-index-label">0{idx + 1}</span>
                </div>

                <h3 className="mode-card-title">{mode.title}</h3>
                <p className="mode-card-body">{mode.body}</p>
              </div>

              <div className="mode-card-footer">
                <span>Active engine</span>
                <span className="mode-action-link">Details ↗</span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
