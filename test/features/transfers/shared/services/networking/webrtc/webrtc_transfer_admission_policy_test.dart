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
  });
}
