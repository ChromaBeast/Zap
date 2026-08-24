export function DeviceShowcase() {
  return (
    <div className="device-showcase">
      <div className="showcase-card">
        {/* Device Stage */}
        <div className="showcase-stage">
          {/* Sender: Phone */}
          <div className="stage-device stage-device--phone">
            <div className="device-notch" />
            <div className="device-screen">
              <div className="screen-header">
                <span className="screen-pill">Nearby</span>
                <span className="screen-signal">Wi-Fi Direct</span>
              </div>
              <div className="screen-file-stack">
                <div className="file-pill">
                  <span className="file-icon">📸</span>
                  <div className="file-info">
                    <strong>Vacation_4K_Recap.mp4</strong>
                    <span>3.2 GB · Original Quality</span>
                  </div>
                </div>
                <div className="file-pill file-pill--faded">
                  <span className="file-icon">📁</span>
                  <div className="file-info">
                    <strong>RAW_Photos_Folder</strong>
                    <span>48 items</span>
                  </div>
                </div>
              </div>
              <div className="screen-action">
                <span className="action-pill">Sending to PC...</span>
              </div>
            </div>
          </div>

          {/* Transfer Wave */}
          <div className="stage-transfer-connector">
            <div className="connector-line">
              <span className="connector-pulse" />
            </div>
            <span className="connector-badge">Direct P2P Stream</span>
          </div>

          {/* Receiver: Laptop / PC */}
          <div className="stage-device stage-device--laptop">
            <div className="laptop-screen">
              <div className="laptop-titlebar">
                <div className="laptop-dots">
                  <span className="dot dot--red" />
                  <span className="dot dot--yellow" />
                  <span className="dot dot--green" />
                </div>
                <span className="laptop-title">Zap for Windows</span>
              </div>
              <div className="laptop-content">
                <div className="incoming-card">
                  <div className="incoming-header">
                    <span className="incoming-badge">Receiving file</span>
                    <span className="incoming-speed">Full LAN Speed</span>
                  </div>
                  <div className="incoming-name">Vacation_4K_Recap.mp4</div>
                  <div className="incoming-progress">
                    <div className="incoming-fill" style={{ width: "82%" }} />
                  </div>
                  <div className="incoming-footer">
                    <span>From Android Phone</span>
                    <span className="verified-text">✓ Exact match</span>
                  </div>
                </div>
              </div>
            </div>
            <div className="laptop-base" />
          </div>
        </div>
      </div>
    </div>
  );
}
