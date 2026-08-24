"use client";

import { useState, useEffect } from "react";

const DEMO_FILES = [
  { name: "4K_Cinema_Edit.mp4", size: 4294967296, formatted: "4.0 GB", icon: "🎬" },
  { name: "ML_Training_Dataset.tar.gz", size: 1879048192, formatted: "1.75 GB", icon: "🧠" },
  { name: "Design_System_Master.zip", size: 681574400, formatted: "650 MB", icon: "🎨" },
];

const ROUTES = [
  { id: "lan", name: "LAN Direct", speedMb: 110, desc: "Local Gigabit Wi-Fi / Ethernet", icon: "⚡" },
  { id: "hotspot", name: "Hotspot Offline", speedMb: 52, desc: "Personal Hotspot (No Internet)", icon: "📡" },
  { id: "webrtc", name: "Remote WebRTC", speedMb: 32, desc: "Direct P2P over Internet", icon: "🌐" },
];

export function TransferSimulator() {
  const [selectedFile, setSelectedFile] = useState(DEMO_FILES[0]);
  const [selectedRoute, setSelectedRoute] = useState(ROUTES[0]);
  const [isTransferring, setIsTransferring] = useState(false);
  const [progress, setProgress] = useState(0);
  const [stage, setStage] = useState<"idle" | "handshake" | "streaming" | "verifying" | "done">("idle");
  const [currentSpeed, setCurrentSpeed] = useState(0);

  useEffect(() => {
    let timer: NodeJS.Timeout;
    if (isTransferring) {
      if (stage === "handshake") {
        timer = setTimeout(() => setStage("streaming"), 600);
      } else if (stage === "streaming") {
        timer = setInterval(() => {
          setProgress((prev) => {
            const next = prev + (selectedRoute.speedMb / 35);
            const jitter = (Math.random() - 0.5) * 8;
            setCurrentSpeed(Math.max(12, selectedRoute.speedMb + jitter));
            if (next >= 100) {
              clearInterval(timer);
              setStage("verifying");
              return 100;
            }
            return next;
          });
        }, 100);
      } else if (stage === "verifying") {
        timer = setTimeout(() => {
          setStage("done");
          setIsTransferring(false);
        }, 700);
      }
    }
    return () => clearInterval(timer);
  }, [isTransferring, stage, selectedRoute]);

  const handleStart = () => {
    setProgress(0);
    setStage("handshake");
    setIsTransferring(true);
  };

  const handleReset = () => {
    setIsTransferring(false);
    setProgress(0);
    setStage("idle");
    setCurrentSpeed(0);
  };

  return (
    <div className="simulator-card">
      <div className="simulator-card__header">
        <div className="simulator-badge">
          <span className="simulator-badge__dot" />
          <span>Interactive P2P Engine Demo</span>
        </div>
        <span className="simulator-tag">Try it live</span>
      </div>

      <div className="simulator-grid">
        {/* Left: Payload & Route Selection */}
        <div className="simulator-controls">
          <div>
            <label className="simulator-label">1. Choose Payload</label>
            <div className="simulator-file-options">
              {DEMO_FILES.map((file) => (
                <button
                  key={file.name}
                  type="button"
                  disabled={isTransferring}
                  onClick={() => {
                    setSelectedFile(file);
                    handleReset();
                  }}
                  className={`simulator-file-btn ${selectedFile.name === file.name ? "is-active" : ""}`}
                >
                  <span className="simulator-file-btn__icon">{file.icon}</span>
                  <div className="simulator-file-btn__meta">
                    <strong>{file.name}</strong>
                    <span>{file.formatted}</span>
                  </div>
                </button>
              ))}
            </div>
          </div>

          <div>
            <label className="simulator-label">2. Select Transport Route</label>
            <div className="simulator-route-options">
              {ROUTES.map((route) => (
                <button
                  key={route.id}
                  type="button"
                  disabled={isTransferring}
                  onClick={() => {
                    setSelectedRoute(route);
                    handleReset();
                  }}
                  className={`simulator-route-btn ${selectedRoute.id === route.id ? "is-active" : ""}`}
                >
                  <div className="simulator-route-btn__top">
                    <span>{route.icon} <strong>{route.name}</strong></span>
                    <span className="simulator-route-btn__speed">~{route.speedMb} MB/s</span>
                  </div>
                  <span className="simulator-route-btn__desc">{route.desc}</span>
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Right: Live Wire Transfer Stage */}
        <div className="simulator-stage">
          <div className="simulator-stage__devices">
            <div className="simulator-device">
              <div className="simulator-device__icon">📱</div>
              <strong>Pixel 9 Pro</strong>
              <span>Sender (Android)</span>
            </div>

            <div className="simulator-wire">
              <div className={`simulator-wire__line ${isTransferring ? "is-active" : ""}`} />
              <div className="simulator-wire__chip">
                {stage === "idle" && "Direct Socket"}
                {stage === "handshake" && "X25519 Handshake..."}
                {stage === "streaming" && `${currentSpeed.toFixed(1)} MB/s`}
                {stage === "verifying" && "SHA-256 Verifying..."}
                {stage === "done" && "Verified 100%"}
              </div>
            </div>

            <div className="simulator-device">
              <div className="simulator-device__icon">💻</div>
              <strong>Windows PC</strong>
              <span>Receiver (Desktop)</span>
            </div>
          </div>

          {/* Progress Container */}
          <div className="simulator-progress-box">
            <div className="simulator-progress-box__top">
              <div className="simulator-status-indicator">
                {stage === "idle" && <span className="status-dot status-dot--idle" />}
                {stage === "handshake" && <span className="status-dot status-dot--amber animate-pulse" />}
                {stage === "streaming" && <span className="status-dot status-dot--cyan animate-pulse" />}
                {stage === "verifying" && <span className="status-dot status-dot--purple animate-pulse" />}
                {stage === "done" && <span className="status-dot status-dot--green" />}
                
                <span className="simulator-status-text">
                  {stage === "idle" && "Ready for direct transfer"}
                  {stage === "handshake" && "Exchanging X25519 ephemeral keys..."}
                  {stage === "streaming" && `Streaming AES-256-GCM chunks (${progress.toFixed(0)}%)`}
                  {stage === "verifying" && "Computing SHA-256 checksum digest..."}
                  {stage === "done" && "Transfer Completed & Integrity Verified!"}
                </span>
              </div>
              <span className="simulator-pct">{progress.toFixed(0)}%</span>
            </div>

            <div className="simulator-track">
              <div
                className="simulator-fill"
                style={{ width: `${progress}%` }}
              />
            </div>

            <div className="simulator-crypto-footer">
              <span>🔒 AES-256-GCM Encrypted</span>
              <span>⚡ Zero Cloud Relay</span>
              <span>✓ SHA-256 Protected</span>
            </div>
          </div>

          <div className="simulator-action-row">
            {!isTransferring && stage !== "done" && (
              <button type="button" onClick={handleStart} className="button button--primary simulator-btn">
                Simulate Direct Transfer
              </button>
            )}
            {isTransferring && (
              <button type="button" onClick={handleReset} className="button button--ghost button--light simulator-btn">
                Cancel Transfer
              </button>
            )}
            {stage === "done" && (
              <button type="button" onClick={handleReset} className="button button--ghost button--light simulator-btn">
                Run Another Test
              </button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
