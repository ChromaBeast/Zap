import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/transfer_workflow_models.dart';

void main() {
  group('TransferWorkflowStatus', () {
    test('wireName round-trips correctly', () {
      for (final status in TransferWorkflowStatus.values) {
        final wireName = status.wireName;
        final restored = TransferWorkflowStatusCodec.fromWireName(wireName);
        expect(restored, status,
            reason: '$status should round-trip via wireName');
      }
    });

    test('identifies terminal states', () {
      expect(TransferWorkflowStatus.completed.isTerminal, isTrue);
      expect(TransferWorkflowStatus.failed.isTerminal, isTrue);
      expect(TransferWorkflowStatus.cancelled.isTerminal, isTrue);
      expect(TransferWorkflowStatus.pending.isTerminal, isFalse);
      expect(TransferWorkflowStatus.transferring.isTerminal, isFalse);
    });

    test('parses alternative wire names', () {
      expect(
        TransferWorkflowStatusCodec.fromWireName('waiting'),
        TransferWorkflowStatus.awaitingAcceptance,
      );
      expect(
        TransferWorkflowStatusCodec.fromWireName('canceled'),
        TransferWorkflowStatus.cancelled,
      );
      expect(
        TransferWorkflowStatusCodec.fromWireName('done'),
        TransferWorkflowStatus.completed,
      );
    });
  });

  group('TransferRouteType', () {
    test('provides readable labels', () {
      expect(TransferRouteType.direct.label, 'Direct');
      expect(TransferRouteType.relay.label, 'Relay');
      expect(TransferRouteType.nearby.label, 'Nearby');
      expect(TransferRouteType.unknown.label, 'Unknown');
    });
  });

  group('TransferVerificationState', () {
    test('only verified state is considered verified', () {
      expect(TransferVerificationState.verified.isVerified, isTrue);
      expect(TransferVerificationState.none.isVerified, isFalse);
      expect(TransferVerificationState.failed.isVerified, isFalse);
      expect(TransferVerificationState.skipped.isVerified, isFalse);
    });
  });

  group('TransferProof', () {
    test('defaults to unverified state', () {
      const proof = TransferProof();
      expect(proof.isVerified, isFalse);
      expect(proof.routeType, TransferRouteType.unknown);
      expect(proof.encrypted, isFalse);
    });

    test('isVerified reflects verificationState', () {
      const verified = TransferProof(
        verificationState: TransferVerificationState.verified,
      );
      expect(verified.isVerified, isTrue);
    });
  });
}
