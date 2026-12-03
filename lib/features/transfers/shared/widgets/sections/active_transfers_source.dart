import 'package:zap/features/transfers/shared/widgets/transfer/dismissed_transfers.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/feedback/transfer_feedback_coordinator.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

/// Whether every transport that reports transfers has registered yet.
bool activeTransferSourcesReady() =>
    Zap.isRegistered<RemoteShareWorkflow>() &&
    Zap.isRegistered<FriendShareWorkflow>() &&
    Zap.isRegistered<OfflineNearbyService>() &&
    Zap.isRegistered<LanDirectTransportService>() &&
    Zap.isRegistered<NearbyNativeTransportService>();

T? _registered<T>() =>
    Zap.isRegistered<T>() ? Zap.maybeFind<T>(logOnFailure: false) : null;

/// Every transport's live transfers in one list. Returns null while any
/// transport is still registering, so callers can show a loading state.
/// Reads signals, so call it inside an `AppSignalBuilder` to stay reactive.
List<ActiveTransfer>? collectActiveTransfers() {
  final remote = _registered<RemoteShareWorkflow>();
  final friend = _registered<FriendShareWorkflow>();
  final offline = _registered<OfflineNearbyService>();
  final lan = _registered<LanDirectTransportService>();
  final native = _registered<NearbyNativeTransportService>();
  if (remote == null ||
      friend == null ||
      offline == null ||
      lan == null ||
      native == null) {
    return null;
  }
  final dismissed = dismissedTransferIds;
  return [
    ...remote.activeRemoteTransfers,
    ...friend.transfers,
    ...lan.activeTransfers,
    ...native.activeTransfers,
    ...offline.activeTransfers,
  ]
      .where((row) => !(row.phase.isTerminal && dismissed.contains(row.id)))
      .toList(growable: false);
}

/// The same five transports as feedback sources, each resolved once it has
/// registered, for `TransferFeedbackCoordinator`.
List<TransferFeedbackSourceResolver> activeTransferFeedbackSources() => [
      () => _source<RemoteShareWorkflow>(
            (w) => TransferFeedbackSource(
              listenable: w.activeRemoteTransfersListenable,
              read: () => w.activeRemoteTransfers,
            ),
          ),
      () => _source<FriendShareWorkflow>(
            (w) => TransferFeedbackSource(
              listenable: w.transfersListenable,
              read: () => w.transfers,
            ),
          ),
      () => _source<LanDirectTransportService>(
            (s) => TransferFeedbackSource(
              listenable: s.activeTransfers,
              read: () => s.activeTransfers,
            ),
          ),
      () => _source<NearbyNativeTransportService>(
            (s) => TransferFeedbackSource(
              listenable: s.activeTransfers,
              read: () => s.activeTransfers,
            ),
          ),
      () => _source<OfflineNearbyService>(
            (s) => TransferFeedbackSource(
              listenable: s.activeTransfers,
              read: () => s.activeTransfers,
            ),
          ),
    ];

TransferFeedbackSource? _source<T>(TransferFeedbackSource Function(T) build) {
  final instance = _registered<T>();
  return instance == null ? null : build(instance);
}
