import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';

void main() {
  group('TransferTelemetryService', () {
    test('keeps only the most recent bounded telemetry events', () {
      final service = TransferTelemetryService(maxEvents: 3);

      service.event('a', 'one');
      service.event('b', 'two');
      service.event('c', 'three');
      service.event('d', 'four');

      expect(service.events.map((event) => event.transferId), ['b', 'c', 'd']);
    });
  });
}
