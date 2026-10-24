# Transfer interruption and progress regressions

The Mac sender log captured a 284,971,490-byte APK transfer stopping after
171,835,392 bytes. Its data channel closed while the peer still reported
connected. That establishes the immediate failure, but does not identify
which event on Android closed the channel.

Code review found and reproduced these independent bugs:

- An incoming ICE-restart offer reset the receiver's entire peer and data
  channel. Renegotiation now uses the existing open channel, keeping the file
  sink, digest and application encryption state. Session validation still
  precedes renegotiation; a signal from a different device/user cannot replace
  the identity of an open session. Closed/failed connections still rebuild.
- Reusing a retained connection left its old idle-expiry timer running. Reuse
  now removes the connection from the idle cache and cancels that deadline.
  Returning it to the cache after a transfer starts a fresh idle window.
- Sender/cloud progress overwrote newer local endpoint byte counts. Receiving
  pages now advance from received bytes, and active senders keep their local
  count rather than delayed cloud echoes. Cloud failure/cancellation remains
  visible. A sender finishing its queue cannot force a receiver to 100%.
- Updating actions re-inferred an explicitly assigned phase from its display
  label. A custom failure such as "Connection closed" could become Preparing.
  Action-only copies now retain the existing phase.

Regression coverage includes signaled ICE restart for negotiated and in-band
channels, invalid restart rejection, receiving a file across restart with its
checksum intact, warm-connection expiry during active reuse, interleaved cloud
progress, and terminal phase preservation. Existing encrypted transfer and
cancellation tests continue to cover their normal paths.

Focused checks:

```sh
flutter test --no-pub test/features/transfers/shared/services/networking/webrtc/webrtc_signaled_peer_workflow_test.dart
flutter test --no-pub test/features/transfers/shared/services/networking/webrtc/webrtc_receive_workflow_test.dart
flutter test --no-pub test/features/transfers/shared/services/transfer/direct/direct_transfer_service_test.dart
flutter test --no-pub test/features/transfers/remote_share/controllers/remote_share_request_lifecycle_test.dart
flutter test --no-pub test/features/transfers/friend_share/controllers/friend_share_receive_test.dart
flutter test --no-pub test/shared/models/active_transfer_test.dart
```

Both endpoints need a build containing these changes. The regressions do not
establish that every native SCTP/ICE failure is resolved. A repeat of the large
APK on the Mac and Android builds, ideally with logs from both devices, remains
the end-to-end check for the reported incident.
