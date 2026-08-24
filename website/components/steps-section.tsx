import { howItWorks } from "@/app/content";

export function StepsSection() {
  return (
    <section id="how-it-works" className="section-dark steps-section">
      <div className="site-container">
        <div className="section-head-split">
          <div>
            <span className="dashed-badge">● Step-by-Step Flow</span>
            <h2 className="section-title">
              Zero complexity. <br />
              <span className="text-yellow-accent">Three direct steps.</span>
            </h2>
          </div>
          <p className="section-desc-inline">
            From file selection to bit-exact verification in seconds. No cloud accounts, no upload waiting, and no links to share.
          </p>
        </div>

        {/* 3 Step Cards */}
        <div className="steps-cards-grid">
          {howItWorks.map((step, idx) => (
            <div key={idx} className="step-box-card">
              <div>
                <div className="step-card-header">
                  <span className="step-huge-index">{step.step}</span>
                  <span className="step-step-badge">Step {idx + 1}</span>
                </div>

                <h3 className="step-card-title">{step.title}</h3>
                <p className="step-card-body">{step.body}</p>
              </div>

              <div className="step-card-footer">
                <span className="step-dot" />
                <span>Protocol verified</span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
