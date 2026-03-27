import 'webrtc_transfer_admission.dart';

class WebRTCTransferAdmissionDecision {
  const WebRTCTransferAdmissionDecision.allow()
      : allowed = true,
        reason = null;

  const WebRTCTransferAdmissionDecision.deny(this.reason) : allowed = false;

  final bool allowed;
  final String? reason;
}

abstract class WebRTCTransferAdmissionPolicy {
  const WebRTCTransferAdmissionPolicy();

  WebRTCTransferAdmissionDecision canAcquire({
    required Iterable<WebRTCTransferAdmission> active,
    required WebRTCTransferAdmission requested,
  });
}

class SingleTransferAdmissionPolicy extends WebRTCTransferAdmissionPolicy {
  const SingleTransferAdmissionPolicy();

  @override
  WebRTCTransferAdmissionDecision canAcquire({
    required Iterable<WebRTCTransferAdmission> active,
    required WebRTCTransferAdmission requested,
  }) {
    if (active.isEmpty) return const WebRTCTransferAdmissionDecision.allow();
    return const WebRTCTransferAdmissionDecision.deny(
        'single_active_admission');
  }
}

class MultiTransferAdmissionPolicy extends WebRTCTransferAdmissionPolicy {
  const MultiTransferAdmissionPolicy();

  @override
  WebRTCTransferAdmissionDecision canAcquire({
    required Iterable<WebRTCTransferAdmission> active,
    required WebRTCTransferAdmission requested,
  }) {
    return const WebRTCTransferAdmissionDecision.allow();
  }
}
