import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission_policy.dart';

void main() {
  group('WebRTCTransferAdmissionPolicy', () {
    const first = WebRTCTransferAdmission(
      context: 'friend_send:one',
      kind: WebRTCTransferAdmissionKind.send,
      transferId: 'one',
    );
    const second = WebRTCTransferAdmission(
      context: 'friend_receive:two',
      kind: WebRTCTransferAdmissionKind.receive,
      transferId: 'two',
    );

    test('single policy rejects a second active admission', () {
      const policy = SingleTransferAdmissionPolicy();

      final decision = policy.canAcquire(
        active: const [first],
        requested: second,
      );

      expect(decision.allowed, isFalse);
      expect(decision.reason, 'single_active_admission');
    });

    test('single policy allows the first admission', () {
      const policy = SingleTransferAdmissionPolicy();

      final decision = policy.canAcquire(
        active: const [],
        requested: first,
      );

      expect(decision.allowed, isTrue);
      expect(decision.reason, isNull);
    });

    test('multi policy still allows concurrent admissions', () {
      const policy = MultiTransferAdmissionPolicy();

      final decision = policy.canAcquire(
        active: const [first],
        requested: second,
      );

      expect(decision.allowed, isTrue);
      expect(decision.reason, isNull);
    });

    test('bounded policy rejects admissions past the configured limit', () {
      const policy = BoundedTransferAdmissionPolicy(maxActiveAdmissions: 2);
      const third = WebRTCTransferAdmission(
        context: 'friend_send:three',
        kind: WebRTCTransferAdmissionKind.send,
        transferId: 'three',
      );

      final decision = policy.canAcquire(
        active: const [first, second],
        requested: third,
      );

      expect(decision.allowed, isFalse);
      expect(decision.reason, 'bounded_active_admission_limit');
    });

    test('bounded policy allows reacquiring the same transfer admission', () {
      const policy = BoundedTransferAdmissionPolicy(maxActiveAdmissions: 1);

      final decision = policy.canAcquire(
        active: const [first],
        requested: first,
      );

      expect(decision.allowed, isTrue);
      expect(decision.reason, isNull);
    });
  });
}
