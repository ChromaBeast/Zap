import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/state/zap.dart';

/// Whether every transport that reports transfers has registered yet.
bool activeTransferSourcesReady() =>
    Zap.isRegistered<RemoteShareWorkflow>() &&
    Zap.isRegistered<FriendShareWorkflow>() &&
    Zap.isRegistered<OfflineNearbyService>() &&
    Zap.isRegistered<LanDirectTransportService>() &&
    Zap.isRegistered<NearbyNativeTransportService>();

/// Every transport's live transfers in one list. Returns null while any
/// transport is still registering, so callers can show a loading state.
/// Reads signals, so call it inside an `AppSignalBuilder` to stay reactive.
List<ActiveTransfer>? collectActiveTransfers() {
  final remote = Zap.maybeFind<RemoteShareWorkflow>();
  final friend = Zap.maybeFind<FriendShareWorkflow>();
  final offline = Zap.maybeFind<OfflineNearbyService>();
  final lan = Zap.maybeFind<LanDirectTransportService>();
  final native = Zap.maybeFind<NearbyNativeTransportService>();
  if (remote == null ||
      friend == null ||
      offline == null ||
      lan == null ||
      native == null) {
    return null;
  }
  return [
    ...remote.activeRemoteTransfers,
    ...friend.transfers,
    ...lan.activeTransfers,
    ...native.activeTransfers,
    ...offline.activeTransfers,
  ];
}
