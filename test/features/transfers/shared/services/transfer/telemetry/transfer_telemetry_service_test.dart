import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';

void main() {
  group('TransferTelemetryService', () {
    test('keeps only the most recent bounded telemetry events', () {
      final service = TransferTelemetryService(maxEvents: 3);

      service.start('a');
      service.start('b');
      service.start('c');
      service.start('d');

      service.event('a', 'one');
      service.event('b', 'two');
      service.event('c', 'three');
      service.event('d', 'four');

      service.end('a', 'success');
      service.end('b', 'success');
      service.end('c', 'success');
      service.end('d', 'success');

      expect(
        service.getRecentEvents(limit: 3).map((event) => event.transferId),
        ['d', 'c', 'b'],
      );
    });

    test('records completed and success as successful outcomes', () {
      final service = TransferTelemetryService();

      service.start('a');
      service.start('b');
      service.start('c');
      service.end('a', 'completed');
      service.end('b', 'success');
      service.end('c', 'failed');

      final outcomes = {
        for (final e in service.getRecentEvents(limit: 3))
          e.transferId: e.outcome,
      };
      expect(outcomes['a'], TelemetryTransferOutcome.success);
      expect(outcomes['b'], TelemetryTransferOutcome.success);
      expect(outcomes['c'], TelemetryTransferOutcome.failed);
    });
  });
}
