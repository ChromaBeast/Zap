import { features, securityPoints } from "@/app/content";

export function FeaturesBento() {
  return (
    <section id="features" className="section-night features-section">
      <div className="site-container">
        {/* Section Header */}
        <div className="section-head-center">
          <h2 className="section-title">
            Full control over <br />
            <span className="text-signal-blue">every single byte.</span>
          </h2>
          <p className="section-desc-center">
            Deep protocol guards, preflight storage validation, and zero-compromise cryptographic security.
          </p>
        </div>

        {/* Feature Grid (6 Cards) */}
        <div className="features-cards-grid">
          {features.map((feature, idx) => (
            <div key={idx} className="feature-box-card">
              <div className="feature-title-row">
                <span className="feature-icon">{feature.icon}</span>
                <h3 className="feature-card-title">{feature.title}</h3>
              </div>
              <p className="feature-card-body">{feature.body}</p>
            </div>
          ))}
        </div>

        {/* Security Highlights Banner (3 Columns) */}
        <div className="security-banner-box">
          <div className="security-grid-cols">
            {securityPoints.map((sec, idx) => (
              <div key={idx} className="security-item">
                <div className="security-index-tag">{sec.tag}</div>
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
