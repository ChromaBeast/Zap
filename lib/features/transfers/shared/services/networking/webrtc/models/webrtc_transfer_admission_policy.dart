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

class BoundedTransferAdmissionPolicy extends WebRTCTransferAdmissionPolicy {
  const BoundedTransferAdmissionPolicy({
    this.maxActiveAdmissions = 3,
  }) : assert(maxActiveAdmissions > 0);

  final int maxActiveAdmissions;

  @override
  WebRTCTransferAdmissionDecision canAcquire({
    required Iterable<WebRTCTransferAdmission> active,
    required WebRTCTransferAdmission requested,
  }) {
    final activeAdmissions = active.toList(growable: false);
    final requestedTransferId = requested.transferId;
    final isExistingAdmission = activeAdmissions.any((admission) {
      return admission.context == requested.context ||
          (requestedTransferId != null &&
              requestedTransferId.isNotEmpty &&
              admission.transferId == requestedTransferId);
    });
    if (isExistingAdmission) {
      return const WebRTCTransferAdmissionDecision.allow();
    }
    if (activeAdmissions.length >= maxActiveAdmissions) {
      return const WebRTCTransferAdmissionDecision.deny(
        'bounded_active_admission_limit',
      );
    }
    return const WebRTCTransferAdmissionDecision.allow();
  }
}
