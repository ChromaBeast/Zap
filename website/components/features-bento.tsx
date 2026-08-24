import { features, securityPoints } from "@/app/content";

export function FeaturesBento() {
  return (
    <section id="features" className="section-night features-section">
      <div className="site-container">
        <div className="section-head-center">
          <span className="dashed-badge">● Engineering &amp; Security</span>
          <h2 className="section-title">
            Full control over <br />
            <span className="text-yellow-accent">every single byte.</span>
          </h2>
          <p className="section-desc-center">
            Engineered with deep protocol guards, preflight storage validation, and local SQLite audit trails.
          </p>
        </div>

        {/* Feature Grid */}
        <div className="features-cards-grid">
          {features.map((feature, idx) => (
            <div key={idx} className="feature-box-card">
              <div className="feature-title-row">
                <span className="feature-dot" />
                <h3 className="feature-card-title">{feature.title}</h3>
              </div>
              <p className="feature-card-body">{feature.body}</p>
            </div>
          ))}
        </div>

        {/* Security Highlights Banner */}
        <div className="security-banner-box">
          <div className="security-grid-cols">
            {securityPoints.map((sec, idx) => (
              <div key={idx} className="security-item">
                <div className="security-index-tag">
                  0{idx + 1} · Security Guard
                </div>
                <h4 className="security-item-title">{sec.title}</h4>
                <p className="security-item-body">{sec.body}</p>
              </div>
            ))}
          </div>
        </div>
      </div>
    </section>
  );
}
