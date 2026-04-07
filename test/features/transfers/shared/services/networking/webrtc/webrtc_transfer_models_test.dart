import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';

void main() {
  group('WebRTCTransferFinalization', () {
    test('round-trips cancelled status with actor and reason', () {
      const finalization = WebRTCTransferFinalization(
        transferId: 'transfer-1',
        status: 'cancelled',
        detail: 'Cancelled by receiver.',
        actor: 'receiver',
        reason: 'user_cancelled',
      );

      expect(finalization.isCancelled, isTrue);
      expect(
        WebRTCTransferFinalization.fromMap(finalization.toMessage()),
        isA<WebRTCTransferFinalization>()
            .having((item) => item.transferId, 'transferId', 'transfer-1')
            .having((item) => item.status, 'status', 'cancelled')
            .having((item) => item.detail, 'detail', 'Cancelled by receiver.')
            .having((item) => item.actor, 'actor', 'receiver')
            .having((item) => item.reason, 'reason', 'user_cancelled'),
      );
    });

    test('throws for blank cancel actor fields', () {
      expect(
        () => WebRTCTransferFinalization.fromMap({
          'id': 'transfer-1',
          'status': 'cancelled',
          'actor': ' ',
        }),
        throwsFormatException,
      );
    });
  });
}
