# Security Audit & Threat Modeling: Nearby Transport Layer

This document details the threat modeling, security analysis, and mitigations for the nearby/offline transport layer in Zap.

---

## 1. Threat Model & Risk Assessment

### Threat 1: Session Hijacking over LAN (Spoofing)
*   **Description**: An attacker on the same local area network (LAN) could spoof their IP address or device identity to hijack a file transfer session, intercepting files meant for another recipient or inject malicious files.
*   **Risk Level**: **High**
*   **Mitigation**: Zap uses X25519 key exchange to establish unique session keys, and all subsequent communications are encrypted using AES-GCM. Session keys are stored in secure storage, preventing raw interception.

### Threat 2: Replay Attacks
*   **Description**: An attacker intercepts encrypted handshakes or transfer chunks and replays them to force the receiver to accept a duplicate or stale payload.
*   **Risk Level**: **Medium**
*   **Mitigation**: Every handshake and session establishment includes a unique cryptographic challenge/response sequence (nonce). Replayed packets are rejected because the nonce is verified to be fresh.

### Threat 3: Key Verification UX (Man-in-the-Middle)
*   **Description**: A Man-in-the-Middle (MitM) attacker intercepts the initial key exchange and establishes separate secure sessions with both sender and receiver.
*   **Risk Level**: **Medium**
*   **Mitigation**: Zap prompts users to confirm a visual and numeric safety fingerprint (out-of-band verification) before starting a transfer. Confirming this verification prevents MitM attacks.

---

## 2. Hardening Recommendations

1.  **Strict Handshake Timouts**: Keep session handshakes bounded to a short window (e.g. 15 seconds) to prevent Denial of Service (DoS) socket exhaustion.
2.  **Ephemerality**: Ensure X25519 session keys are strictly ephemeral and wiped from memory as soon as the transfer finishes or is cancelled.
3.  **Out-of-band QR Verification**: Leverage the QR-code scanner to verify target identity keys automatically.
