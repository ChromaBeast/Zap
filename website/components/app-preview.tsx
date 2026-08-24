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
        <div className="preview-window-title">Zap — Local Direct Transfer</div>
        <div className="preview-status-badge">
          <span className="status-indicator-dot" />
          <span>LAN Direct · 114.8 MB/s</span>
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
                <div className="transfer-title">ML_Dataset_Weights_v4/</div>
                <div className="transfer-sub">18 files · 4.80 GB · Target: Pixel 9 Pro (192.168.1.142)</div>
              </div>
            </div>
            <div className="transfer-chip">
              <code>AES-256-GCM</code>
            </div>
          </div>

          {/* Progress Bar */}
          <div className="transfer-progress-track">
            <div className="transfer-progress-fill" style={{ width: "68%" }} />
          </div>

          <div className="active-transfer-card__bottom">
            <span className="telemetry-speed">⚡ 114.8 MB/s</span>
            <span className="telemetry-bytes">3.26 GB / 4.80 GB</span>
            <span className="telemetry-integrity">SHA-256: verified in-flight</span>
          </div>
        </div>

        {/* Discovery & Peer Roster */}
        <div className="peers-section">
          <div className="peers-section-header">
            <span>Nearby Discovery (mDNS &amp; UDP Multicast)</span>
            <span className="peers-count">2 devices ready</span>
          </div>

          <div className="peers-grid">
            <div className="peer-card peer-card--active">
              <div className="peer-card__left">
                <div className="peer-avatar">📱</div>
                <div className="peer-info">
                  <div className="peer-name">Pixel 9 Pro</div>
                  <div className="peer-meta">Android 15 · 192.168.1.142</div>
                </div>
              </div>
              <span className="peer-state-badge peer-state-badge--streaming">Streaming</span>
            </div>

            <div className="peer-card">
              <div className="peer-card__left">
                <div className="peer-avatar">💻</div>
                <div className="peer-info">
                  <div className="peer-name">ThinkPad X1</div>
                  <div className="peer-meta">Windows 11 · 192.168.1.88</div>
                </div>
              </div>
              <span className="peer-state-badge">Connected</span>
            </div>

            <div className="peer-card peer-card--action">
              <div className="peer-card__left">
                <div className="peer-avatar">📷</div>
                <div className="peer-info">
                  <div className="peer-name">Pair via QR</div>
                  <div className="peer-meta">Out-of-band verification</div>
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
