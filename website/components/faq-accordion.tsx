"use client";

import { useState } from "react";

const FAQS = [
  {
    q: "Do my files ever get stored or cached on any server?",
    a: "No. Never. Zap is strictly peer-to-peer. Transferred payloads stream directly from the sender's device storage to the receiver's device storage over encrypted sockets or WebRTC data channels. Central servers are used solely for identity and signaling to introduce the two devices.",
  },
  {
    q: "Is there a file size limit?",
    a: "No arbitrary file size caps. Whether you are sending a 50 KB text file or a 100 GB virtual machine disk image, Zap streams chunk-by-chunk with streaming SHA-256 verification and preflight disk space validation on the receiver.",
  },
  {
    q: "Does Zap work without an internet connection?",
    a: "Yes! In 'Offline Nearby' mode, Zap runs over your local Wi-Fi router or a personal mobile hotspot. No cell data or internet connection is required to discover devices and transfer files at full LAN wire speeds.",
  },
  {
    q: "How does Zap ensure my transfers are secure?",
    a: "Nearby transfers use X25519 Elliptic-Curve Diffie-Hellman key exchange and AES-256-GCM authenticated encryption with per-packet nonces. Remote transfers use DTLS 1.3 / SRTP over WebRTC. Recipient verification codes and QR scanning prevent Man-in-the-Middle attacks.",
  },
  {
    q: "What platforms are supported?",
    a: "Zap is natively built with Flutter for Android and Windows. You can transfer files seamlessly between Android phones/tablets and Windows desktop PCs, or between two devices on the same platform.",
  },
  {
    q: "How do I permanently delete my account and data?",
    a: "You have complete control. In the app, navigate to Profile > Account & Data > Delete Account. This immediately invokes a secure Cloud Function that permanently deletes your profile, friend relations, requests, and signaling history from the server.",
  },
];

export function FaqAccordion() {
  const [openIndex, setOpenIndex] = useState<number | null>(0);

  const toggle = (index: number) => {
    setOpenIndex((prev) => (prev === index ? null : index));
  };

  return (
    <div className="faq-list">
      {FAQS.map((faq, i) => {
        const isOpen = openIndex === i;
        return (
          <div key={faq.q} className={`faq-item ${isOpen ? "is-open" : ""}`}>
            <button
              type="button"
              className="faq-question-btn"
              onClick={() => toggle(i)}
              aria-expanded={isOpen}
            >
              <span>{faq.q}</span>
              <span className="faq-toggle-icon">{isOpen ? "−" : "+"}</span>
            </button>
            {isOpen && (
              <div className="faq-answer-panel">
                <p>{faq.a}</p>
              </div>
            )}
          </div>
        );
      })}
    </div>
  );
}
