part of 'auto_transfer_orchestrator.dart';

const _friendLanTransportId = 'friend_lan_secure';

List<TransferTransport> _transportsForMode(
  List<TransferTransport> transports,
  TransferSendMode mode,
) =>
    transports
        .where((transport) => switch (mode) {
              TransferSendMode.auto => true,
              TransferSendMode.remote =>
                transport.id == SmartTransferConnectionSubtype.webrtcDirect,
              TransferSendMode.local => {
                  SmartTransferConnectionSubtype.lanSocket,
                  SmartTransferConnectionSubtype.nearbyNative,
                  SmartTransferConnectionSubtype.nearbyCompat,
                  _friendLanTransportId,
                }.contains(transport.id),
            })
        .toList();

String _unavailableRouteMessage(TransferSendMode mode) => mode ==
        TransferSendMode.local
    ? 'Local connection unavailable. Connect both devices to the same Wi-Fi or hotspot, or choose Remote.'
    : 'No available transfer route could start.';

double _score(TransportProbeResult probe, double qualityAdjustment) =>
    probe.score + qualityAdjustment;
