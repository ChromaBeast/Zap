class PrivacyPolicyFallback {
  PrivacyPolicyFallback._();

  static const String markdown = '''
# Zap Privacy Policy

**Effective Date:** August 25, 2026  
**Version:** 2.1.0  

Zap is a peer-to-peer file-sharing application for Android and Windows. This Privacy Policy describes the information Zap processes and the controls available to you.

---

## 1. File Transfers and Security

Zap is designed around a fundamental security principle: **Your files are your own.**

* **Peer-to-Peer Transfers:** Files transfer between sender and recipient over local Wi-Fi, hotspot, or WebRTC. When a direct WebRTC path is unavailable, encrypted traffic may pass through a TURN relay.
* **File Storage:** Zap does not intentionally upload file contents to Firebase or store them on Zap servers. Files and transfer history may remain on the devices involved.
* **Encryption Limits:** Transfer paths use encryption. WebRTC adds an application-layer encryption step, but its keys are exchanged through account-backed signaling without cryptographic identity authentication. This layer should not be understood as protection against a compromised account server.
* **Content Handling:** Zap does not index or intentionally inspect the contents of files you transfer.

---

## 2. Information We Process

While file payloads never touch our servers, Zap processes minimal operational data necessary to facilitate discovery, signaling, and session management.

### A. Account & Profile Data
* **Authentication:** When you register or sign in, we process your email address and unique Firebase Authentication User Identifier (UID).
* **Public Profile:** Your chosen display name, avatar icon, and device identifier so your contacts can recognize you.
* **Social Connections:** Your friend list, outgoing/incoming friend requests, and blocked user lists.

### B. Signaling & Session Metadata (Ephemeral)
* **WebRTC Signaling:** To establish a direct connection across networks, devices exchange Session Description Protocol (SDP) offers/answers and Interactive Connectivity Establishment (ICE) candidate IP addresses. This signaling data is strictly ephemeral and discarded once the peer connection is established.
* **Transfer Coordination:** File metadata (file names, sizes, MIME types, and SHA-256 integrity checksums) is exchanged directly between peers to verify storage capacity and transfer integrity.

### C. Local Device Data
* **Transfer History:** Records of completed, interrupted, or received transfers are saved exclusively on your local device database (Drift). You can clear this history at any time.
* **Local Preferences:** App settings, theme preferences, and discovered device caches stored locally on your device.

---

## 3. Cryptographic Security & Transport Protocols

Zap implements defense-in-depth cryptographic security across all transfer paths:

1. **Nearby / Offline Transfers (LAN & Hotspot):**
   * **Key Exchange:** Ephemeral **X25519** Elliptic-Curve Diffie-Hellman (ECDH) key exchange generates unique per-session keys.
   * **Payload Encryption:** Transfer chunks use **AES-256-GCM** authenticated encryption with unique per-session nonces.
   * **Out-of-band Verification:** Safety numbers and QR verification allow visual verification of peer identity keys before transferring.

2. **Remote Transfers (Internet):**
   * Transferred over WebRTC data channels protected by DTLS. An additional application-layer key exchange is used, but it is not authenticated against a compromised account server.
   * Optional **Privacy Relay (TURN Only)** mode hides your local IP address behind encrypted TURN relay nodes when preferred.

3. **Integrity Validation:**
   * When a checksum is provided, Zap compares the saved file with it to detect a mismatch or accidental corruption. A checksum alone does not authenticate the sender.

---

## 4. Device Permissions & Purpose

Zap requests only the permissions necessary to provide its core functionality. You can grant or revoke these permissions at any time through your operating system settings:

* **Camera (Android):** Exclusively used to scan recipient pairing QR codes. Images or video streams are never recorded, saved, or uploaded.
* **Files (Android & Windows):** The system file picker lets you choose files to send and select a destination for received files. Android does not require broad photo, video, audio, or storage access for this flow.
* **Local Network & Wi-Fi (Android & Windows):** Enables Network Service Discovery (NSD) and UDP multicast to discover nearby Zap devices on the same local network.
* **Notifications (Android & Windows):** Displays active transfer progress in the foreground, background transfer completion status, and incoming transfer requests.
* **Nearby Devices / Location (Android):** Required by Android OS for Wi-Fi Direct and local network discovery; Zap never tracks your GPS location.

---

## 5. Third-Party Sub-processors

To provide authentication, real-time signaling, and crash reliability, Zap uses Google Firebase infrastructure:

* **Firebase Authentication:** User sign-in and session token verification.
* **Cloud Firestore & Realtime Database:** Ephemeral WebRTC signaling, friend request handshakes, and public profile lookup.
* **Cloud Functions:** Serverless operations including secure account deletion automation.
* **Firebase Cloud Messaging (FCM):** Push notifications for incoming transfer requests and friend alerts.
* **Firebase Crashlytics:** Anonymized crash logs and diagnostics to identify and fix application bugs.
* **STUN / TURN Relays:** Standard NAT-traversal services. TURN relays carry encrypted WebRTC traffic. Zap does not provide relay services with transfer keys, but the app-layer key exchange depends on account-backed signaling.

Each sub-processor operates under strict privacy and security terms compliant with GDPR and international data protection regulations.

---

## 6. Data Retention, Deletion, and User Control

You maintain complete ownership and control over your data:

* **In-App Account Deletion:** You can permanently delete your account at any time via **Profile > Account & Data > Delete Account**. This immediately triggers an automated Cloud Function that permanently deletes your profile, friend relations, requests, and signaling records.
* **Local Data Erasure:** Uninstalling the app or using "Clear Data" in your device settings removes all local databases, cached preferences, and temporary transfer artifacts.
* **Peer Data Boundary:** Files already received by a peer device are stored locally on that peer's storage and remain governed by their own device controls.

---

## 7. Your Legal Rights (GDPR, CCPA & Global)

Depending on your jurisdiction, you have the right to:
* **Access & Portability:** Request a copy of the personal metadata associated with your account.
* **Erasure:** Request complete erasure of your account and server-side records.
* **Revoke Consent:** Revoke device permissions at any time via your system settings.
* **Object to Processing:** Contact us to object to or restrict specific processing operations.

---

## 8. Children's Privacy

Zap is not directed to children under the age of 13 (or under 16 in the European Economic Area). We do not knowingly collect personal information from children. If you become aware that a child has provided us with personal data, please contact us immediately.

---

## 9. Policy Updates

We may update this Privacy Policy periodically to reflect new features, security enhancements, or legal requirements. When updates occur, the updated policy is published at this URL and dynamically reflected inside the Zap application with a refreshed revision date.

---

## 10. Contact & Support

For privacy inquiries, questions regarding our cryptographic architecture, or data requests:

* **Email:** [hello@sheershjaiswal.in](mailto:hello@sheershjaiswal.in)  
* **Developer:** Sheersh Jaiswal  
* **Website:** [https://zap.sheershjaiswal.in](https://zap.sheershjaiswal.in)  
''';
}
