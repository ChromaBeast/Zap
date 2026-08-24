"use client";

import { useState } from "react";

const MODES_DATA = [
  {
    id: "nearby",
    title: "Offline Nearby",
    badge: "Fastest · No Internet",
    tagline: "Gigabit-speed local streaming right across the room.",
    story:
      "When you're on the same Wi-Fi network or connected via personal hotspot, Zap skips the internet entirely. It uses Network Service Discovery (NSD) and UDP multicast to instantly find nearby devices, exchanges X25519 identity keys, and streams encrypted AES-256-GCM chunks directly over local TCP sockets.",
    highlights: [
      "Reaches up to 100+ MB/s over Wi-Fi 6 or Gigabit Ethernet",
      "Works 100% offline on flights, subways, or remote locations",
      "Preserves full folder hierarchies without archive compression",
    ],
    technicalSpec: "Protocol: TCP Sockets · Discovery: NSD / UDP Multicast · Crypto: X25519 + AES-256-GCM",
  },
  {
    id: "remote",
    title: "Remote WebRTC",
    badge: "Cross-Network · P2P",
    tagline: "Send massive files to friends anywhere across the globe.",
    story:
      "Need to send a 10 GB file to someone in another city? Most apps force you to upload to a slow cloud drive, wait for processing, and share an expiring link. Zap negotiates a direct peer-to-peer WebRTC data channel through Firebase signaling, streaming your data straight between your machines with DTLS-SRTP encryption.",
    highlights: [
      "True Peer-to-Peer without intermediate cloud storage limits",
      "Optional Privacy Relay (TURN Only) to mask your public IP address",
      "Streaming SHA-256 validation prevents data corruption",
    ],
    technicalSpec: "Protocol: WebRTC DataChannels · Signaling: Firebase RTDB · Security: DTLS 1.3 / SRTP",
  },
  {
    id: "friends",
    title: "Friend Sessions",
    badge: "Trusted · 1-Click",
    tagline: "Pair once. Share anytime without re-scanning QR codes.",
    story:
      "Add your frequent collaborators or personal secondary devices once. Zap maintains a cryptographically verified friend roster. You can beam files with explicit push-to-accept handshakes, full session notifications, and automated retry management.",
    highlights: [
      "Zero account-sharing or public link exposure",
      "Explicit recipient acceptance prevents unsolicited incoming files",
      "Complete session records saved locally in Drift SQLite",
    ],
    technicalSpec: "Roster: Firestore Encrypted Profiles · Notifications: FCM · Storage: Local Drift",
  },
];

export function ModeTabs() {
  const [activeTab, setActiveTab] = useState(MODES_DATA[0].id);
  const activeMode = MODES_DATA.find((m) => m.id === activeTab)!;

  return (
    <div className="mode-tabs-container">
      {/* Tab Navigation */}
      <div className="mode-tabs-nav" role="tablist">
        {MODES_DATA.map((mode) => (
          <button
            key={mode.id}
            type="button"
            role="tab"
            aria-selected={activeTab === mode.id}
            onClick={() => setActiveTab(mode.id)}
            className={`mode-tab-btn ${activeTab === mode.id ? "is-active" : ""}`}
          >
            <div className="mode-tab-btn__label">
              <strong>{mode.title}</strong>
              <span>{mode.badge}</span>
            </div>
          </button>
        ))}
      </div>

      {/* Tab Content Panel */}
      <div className="mode-tab-panel">
        <div className="mode-tab-panel__content">
          <div className="mode-tab-panel__header">
            <span className="mode-badge">{activeMode.badge}</span>
            <h3>{activeMode.tagline}</h3>
          </div>

          <p className="mode-tab-panel__story">{activeMode.story}</p>

          <div className="mode-tab-panel__highlights">
            <h4>Why users love this mode:</h4>
            <ul>
              {activeMode.highlights.map((item) => (
                <li key={item}>
                  <span className="check-bullet">✓</span>
                  <span>{item}</span>
                </li>
              ))}
            </ul>
          </div>

          <div className="mode-tab-panel__tech">
            <span className="tech-label">Architecture:</span>
            <code>{activeMode.technicalSpec}</code>
          </div>
        </div>
      </div>
    </div>
  );
}
