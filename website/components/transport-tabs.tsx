"use client";

import { useState } from "react";

const TRANSPORTS = [
  {
    id: "nearby",
    title: "1. Offline Nearby Transport",
    subtitle: "Local Wi-Fi & Hotspot",
    description:
      "Direct raw TCP socket streaming over local Wi-Fi or mobile hotspots. Skips external servers, firewalls, and internet transit completely for maximum hardware line rate.",
    specs: [
      { key: "Discovery Protocol", value: "Network Service Discovery (mDNS) + UDP Presence" },
      { key: "Transport Channel", value: "Direct Raw TCP Sockets" },
      { key: "Authentication", value: "X25519 Elliptic-Curve Diffie-Hellman Key Exchange" },
      { key: "Payload Encryption", value: "AES-256-GCM authenticated chunk streaming" },
      { key: "Network Dependency", value: "Zero Internet required (100% Offline)" },
      { key: "Typical Speeds", value: "80 – 120+ MB/s on Gigabit Wi-Fi 6 / Ethernet" },
    ],
  },
  {
    id: "webrtc",
    title: "2. Remote WebRTC Transport",
    subtitle: "Peer-to-Peer over Internet",
    description:
      "Negotiates direct peer-to-peer data channels between devices across different networks using Firebase Realtime Database for signaling, with optional TURN relay for strict NATs.",
    specs: [
      { key: "Signaling Engine", value: "Firebase Realtime Database & Firestore" },
      { key: "Data Channel", value: "WebRTC SCTP DataChannels over DTLS 1.3" },
      { key: "Media Security", value: "DTLS / SRTP cryptographic handshake" },
      { key: "NAT Traversal", value: "STUN + coTURN relay fallback (masks public IP)" },
      { key: "Server Storage", value: "0 bytes stored on signaling servers" },
      { key: "Integrity Verification", value: "Streaming SHA-256 validation on receipt" },
    ],
  },
  {
    id: "friends",
    title: "3. Friend Session Graph",
    subtitle: "Permissioned Contacts",
    description:
      "Maintains a persistent roster of paired devices and mutual contacts. Sends files with explicit push-to-accept confirmations, notification wakeups, and automatic session resume.",
    specs: [
      { key: "Pairing Method", value: "One-time dynamic QR code or mutual user request" },
      { key: "Push Wakeup", value: "Firebase Cloud Messaging (FCM) high-priority signals" },
      { key: "Local Database", value: "Drift SQLite for local audit trails and paths" },
      { key: "Access Control", value: "Explicit receiver confirmation before data streams" },
      { key: "Account Management", value: "Single-click Cloud Function data deletion" },
      { key: "File System Support", value: "Batch transfer with relative directory tree preservation" },
    ],
  },
];

export function TransportTabs() {
  const [activeId, setActiveId] = useState(TRANSPORTS[0].id);
  const active = TRANSPORTS.find((t) => t.id === activeId)!;

  return (
    <div className="transports-card">
      {/* Navigation Headers */}
      <div className="transports-header-tabs" role="tablist">
        {TRANSPORTS.map((t) => (
          <button
            key={t.id}
            type="button"
            role="tab"
            aria-selected={activeId === t.id}
            onClick={() => setActiveId(t.id)}
            className={`transport-tab-btn ${activeId === t.id ? "is-active" : ""}`}
          >
            <span className="transport-tab-btn__title">{t.title}</span>
            <span className="transport-tab-btn__sub">{t.subtitle}</span>
          </button>
        ))}
      </div>

      {/* Tab Panel */}
      <div className="transport-body">
        <div className="transport-summary">
          <h3>{active.title}</h3>
          <p>{active.description}</p>
        </div>

        <div className="transport-spec-grid">
          {active.specs.map((s) => (
            <div key={s.key} className="spec-item">
              <span className="spec-label">{s.key}</span>
              <span className="spec-value">{s.value}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}
