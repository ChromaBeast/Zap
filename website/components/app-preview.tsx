export function AppPreview() {
  return (
    <div className="app-preview-shell">
      {/* Window Title Bar */}
      <div className="preview-titlebar">
        <div className="preview-traffic-lights">
          <span className="dot dot--close" />
          <span className="dot dot--minimize" />
          <span className="dot dot--maximize" />
        </div>
        <div className="preview-window-title">Zap — Nearby Transfer</div>
        <div className="preview-status-badge">
          <span className="status-indicator-dot" />
          <span>LAN · NSD discovered · AES-256-GCM</span>
        </div>
      </div>

      {/* Main App Stage */}
      <div className="preview-viewport">
        {/* Active Session Card */}
        <div className="active-transfer-card">
          <div className="active-transfer-card__top">
            <div className="transfer-meta">
              <div className="transfer-icon-box">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                  <path d="M4 20h16a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2h-7.93a2 2 0 0 1-1.66-.9l-.82-1.2A2 2 0 0 0 7.93 3H4a2 2 0 0 0-2 2v13c0 1.1.9 2 2 2Z"/>
                </svg>
              </div>
              <div className="transfer-details">
                <div className="transfer-title">project_exports/ <span className="transfer-count">12 files</span></div>
                <div className="transfer-sub">Receiving from Android device on local Wi-Fi</div>
              </div>
            </div>
            <div className="transfer-chip">
              <code>AES-256-GCM</code>
            </div>
          </div>

          {/* Progress Bar */}
          <div className="transfer-progress-track">
            <div className="transfer-progress-fill" style={{ width: "61%" }} />
          </div>

          <div className="active-transfer-card__bottom">
            <span className="telemetry-speed">7 of 12 files</span>
            <span className="telemetry-bytes">1.82 GB received</span>
            <span className="telemetry-integrity">SHA-256 verified in-flight</span>
          </div>
        </div>

        {/* Discovery Roster */}
        <div className="peers-section">
          <div className="peers-section-header">
            <span>NSD Discovery — Local Network</span>
            <span className="peers-count">mDNS · UDP multicast</span>
          </div>

          <div className="peers-grid">
            <div className="peer-card peer-card--active">
              <div className="peer-card__left">
                <div className="peer-avatar-icon">
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <rect x="5" y="2" width="14" height="20" rx="2" ry="2"/>
                    <line x1="12" y1="18" x2="12.01" y2="18"/>
                  </svg>
                </div>
                <div className="peer-info">
                  <div className="peer-name">Android device</div>
                  <div className="peer-meta">Nearby · Verified identity</div>
                </div>
              </div>
              <span className="peer-state-badge peer-state-badge--streaming">Sending</span>
            </div>

            <div className="peer-card">
              <div className="peer-card__left">
                <div className="peer-avatar-icon">
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <rect x="2" y="3" width="20" height="14" rx="2" ry="2"/>
                    <line x1="8" y1="21" x2="16" y2="21"/>
                    <line x1="12" y1="17" x2="12" y2="21"/>
                  </svg>
                </div>
                <div className="peer-info">
                  <div className="peer-name">Windows PC</div>
                  <div className="peer-meta">Nearby · Idle</div>
                </div>
              </div>
              <span className="peer-state-badge">Connected</span>
            </div>

            <div className="peer-card peer-card--action">
              <div className="peer-card__left">
                <div className="peer-avatar-icon">
                  <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                    <polyline points="22 12 18 12 15 21 9 3 6 12 2 12"/>
                  </svg>
                </div>
                <div className="peer-info">
                  <div className="peer-name">QR pairing</div>
                  <div className="peer-meta">Out-of-band key verification</div>
                </div>
              </div>
              <span className="peer-state-badge peer-state-badge--action">Scan</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
