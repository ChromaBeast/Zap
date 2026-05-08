import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';

class SmartTransferRoutePlanner extends AppResource {
  SmartTransferRoutePlanner({
    AuthService? authService,
    DeviceService? deviceService,
    OfflineNearbyService? localNearbyService,
    LanDiscoveryService? lanDiscoveryService,
    LanDirectTransportService? lanDirectTransportService,
    NearbyNativeTransportService? nearbyNativeTransportService,
  })  : _authService = authService ?? AppResources.find<AuthService>(),
        _deviceService = deviceService ?? AppResources.find<DeviceService>(),
        _localNearbyService = localNearbyService ?? AppResources.find<OfflineNearbyService>(),
        _lanDiscoveryService =
            lanDiscoveryService ??
                (AppResources.isRegistered<LanDiscoveryService>()
                    ? AppResources.find<LanDiscoveryService>()
                    : null),
        _lanDirectTransportService =
            lanDirectTransportService ?? AppResources.find<LanDirectTransportService>(),
        _nearbyNativeTransportService = nearbyNativeTransportService ??
            AppResources.find<NearbyNativeTransportService>();

  final AuthService _authService;
  final DeviceService _deviceService;
  final OfflineNearbyService _localNearbyService;
  final LanDiscoveryService? _lanDiscoveryService;
  final LanDirectTransportService _lanDirectTransportService;
  final NearbyNativeTransportService _nearbyNativeTransportService;

  Future<SmartTransferRouteResult> planForDevice(DeviceModel device) async {
    final myUid = _authService.currentUserId;
    final sameAccount = myUid != null && myUid.isNotEmpty;
    final sameLocalNetwork = _deviceService.isLikelySameLocalNetwork(device);
    final autoAcceptPolicy = sameAccount
        ? SmartTransferAutoAcceptPolicy.automatic
        : SmartTransferAutoAcceptPolicy.manual;
    final notes = <String>[
      if (sameAccount) 'same_account',
      if (sameLocalNetwork) 'same_local_network',
    ];

    final resolvedLanEndpoint = myUid == null
        ? null
        : _lanDiscoveryService?.resolvedEndpointForDevice(myUid, device.id);
    final canUseLan = _lanDirectTransportService.canAttemptDevice(
      device,
      sameAccount: sameAccount,
    ) &&
        resolvedLanEndpoint != null;
    if (canUseLan) {
      return SmartTransferRouteResult(
        selectedRoute: SmartTransferRouteKind.lan,
        connectionSubtype: SmartTransferConnectionSubtype.lanSocket,
        fallbackChain: _deviceFallbackChain(),
        autoAcceptPolicy: autoAcceptPolicy,
        sameAccount: sameAccount,
        sameLocalNetwork: sameLocalNetwork,
        matchedDeviceId: device.id,
        notes: <String>[
          ...notes,
          'lan_direct_capable',
          'lan_discovery_resolved',
        ],
      );
    }

    if (_nearbyNativeTransportService.isAvailable) {
      final nativePeer = myUid == null
          ? null
          : await _nearbyNativeTransportService.waitForDevicePeer(
              uid: myUid,
              deviceId: device.id,
            );
      if (nativePeer != null) {
        return SmartTransferRouteResult(
          selectedRoute: SmartTransferRouteKind.nearby,
          connectionSubtype: SmartTransferConnectionSubtype.nearbyNative,
          fallbackChain: const <String>[SmartTransferRouteKind.remote],
          autoAcceptPolicy: autoAcceptPolicy,
          sameAccount: sameAccount,
          sameLocalNetwork: sameLocalNetwork,
          matchedNearbyPeer: true,
          matchedDeviceId: device.id,
          matchedUserId: myUid,
          notes: <String>[
            ...notes,
            'nearby_native_peer_matched',
          ],
        );
      }
    }

    final nearbyPeer = myUid == null
        ? null
        : await _localNearbyService.waitForDevicePeer(
            uid: myUid,
            deviceId: device.id,
          );
    if (nearbyPeer != null) {
      return SmartTransferRouteResult(
        selectedRoute: SmartTransferRouteKind.nearby,
        connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
        fallbackChain: const <String>[SmartTransferRouteKind.remote],
        autoAcceptPolicy: autoAcceptPolicy,
        sameAccount: sameAccount,
        sameLocalNetwork: sameLocalNetwork,
        matchedNearbyPeer: true,
        matchedDeviceId: device.id,
        matchedUserId: myUid,
        notes: <String>[
          ...notes,
          'nearby_compat_peer_matched',
        ],
      );
    }

    return SmartTransferRouteResult(
      selectedRoute: SmartTransferRouteKind.remote,
      connectionSubtype: SmartTransferConnectionSubtype.webrtcDirect,
      fallbackChain: const <String>[],
      autoAcceptPolicy: autoAcceptPolicy,
      sameAccount: sameAccount,
      sameLocalNetwork: sameLocalNetwork,
      matchedDeviceId: device.id,
      matchedUserId: myUid,
      notes: <String>[
        ...notes,
        'remote_fallback',
      ],
    );
  }

  Future<SmartTransferRouteResult> planForFriend(Friend friend) async {
    if (_nearbyNativeTransportService.isAvailable) {
      final nativePeer = await _nearbyNativeTransportService.waitForUserPeer(
        friend.friendUserId,
      );
      if (nativePeer != null) {
        return SmartTransferRouteResult(
          selectedRoute: SmartTransferRouteKind.nearby,
          connectionSubtype: SmartTransferConnectionSubtype.nearbyNative,
          fallbackChain: const <String>[SmartTransferRouteKind.remote],
          autoAcceptPolicy: SmartTransferAutoAcceptPolicy.manual,
          sameAccount: false,
          sameLocalNetwork: false,
          matchedNearbyPeer: true,
          matchedUserId: friend.friendUserId,
          notes: const <String>['nearby_native_peer_matched'],
        );
      }
    }

    final nearbyPeer =
        await _localNearbyService.waitForUserPeer(friend.friendUserId);
    if (nearbyPeer != null) {
      return SmartTransferRouteResult(
        selectedRoute: SmartTransferRouteKind.nearby,
        connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
        fallbackChain: <String>[SmartTransferRouteKind.remote],
        autoAcceptPolicy: SmartTransferAutoAcceptPolicy.manual,
        sameAccount: false,
        sameLocalNetwork: false,
        matchedNearbyPeer: true,
        matchedUserId: friend.friendUserId,
        notes: const <String>['nearby_compat_peer_matched'],
      );
    }

    return SmartTransferRouteResult(
      selectedRoute: SmartTransferRouteKind.remote,
      connectionSubtype: SmartTransferConnectionSubtype.webrtcDirect,
      fallbackChain: <String>[],
      autoAcceptPolicy: SmartTransferAutoAcceptPolicy.manual,
      sameAccount: false,
      sameLocalNetwork: false,
      matchedUserId: friend.friendUserId,
      notes: const <String>['remote_fallback'],
    );
  }

  List<String> _deviceFallbackChain() {
    if (_nearbyNativeTransportService.isAvailable) {
      return const <String>[
        SmartTransferRouteKind.nearby,
        SmartTransferRouteKind.remote,
      ];
    }
    return const <String>[SmartTransferRouteKind.remote];
  }
}
