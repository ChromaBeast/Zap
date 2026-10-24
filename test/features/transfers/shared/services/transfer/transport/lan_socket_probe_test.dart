import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';

import '../../../../../../support/smart_transfer_test_support.dart';

class _Lan extends Fake implements LanDirectTransportService {
  bool ready = true;

  @override
  bool canAttemptDevice(DeviceModel device, {required bool sameAccount}) =>
      sameAccount && ready;
}

void main() {
  final target = AutoTransferTarget.device(sampleDevice(), ownerUid: 'me');

  test('advertised LAN address is usable without an NSD cache', () async {
    final refresh = Completer<void>();
    var refreshCalls = 0;
    final transport = LanSocketTransferTransport(
      lanTransport: _Lan(),
      lanDiscoveryService: null,
      refreshNetworkContext: () {
        refreshCalls++;
        return refresh.future;
      },
    );

    final probe = await transport.probe(target);

    expect(probe.available, isTrue);
    expect(probe.metadata, isNull);
    expect(refreshCalls, 0);
  });

  test('cold LAN probe retries after network context becomes ready', () async {
    final lan = _Lan()..ready = false;
    final refresh = Completer<void>();
    final transport = LanSocketTransferTransport(
      lanTransport: lan,
      lanDiscoveryService: null,
      refreshNetworkContext: () => refresh.future,
    );
    final probe = transport.probe(target);
    lan.ready = true;
    refresh.complete();

    expect((await probe).available, isTrue);
  });

  test('network refresh does not make an unreachable LAN device available',
      () async {
    final transport = LanSocketTransferTransport(
      lanTransport: _Lan()..ready = false,
      lanDiscoveryService: null,
      refreshNetworkContext: () async {},
    );

    expect((await transport.probe(target)).available, isFalse);
  });
}
