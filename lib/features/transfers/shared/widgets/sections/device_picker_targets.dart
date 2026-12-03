import 'package:material_ui/material_ui.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/models/device_model.dart';
import 'device_picker_card.dart';

/// Presentation shared by the home recipient list and the send sheet.
abstract final class DevicePickerTargets {
  static PickerTarget nearby(LocalNearbyPeer peer,
      {required VoidCallback onTap}) {
    final name = peer.displayName.trim();
    return PickerTarget(
      name: name.isEmpty ? AppCopy.text('uiTargetNearbyDevice') : name,
      type: _deviceType(name),
      kind: PickerTargetKind.nearby,
      isOnline: true,
      connectionLabel: AppCopy.text(peer.address.isNotEmpty
          ? 'uiTargetOnYourNetwork'
          : 'uiTargetCloseBy'),
      onTap: onTap,
    );
  }

  static PickerTarget device(
    DeviceModel device, {
    required TransferSendMode mode,
    required bool sameLocalNetwork,
    required VoidCallback onTap,
    VoidCallback? onRemoveTap,
  }) {
    return PickerTarget(
      name: device.name,
      type: _deviceType(device.os),
      kind: PickerTargetKind.ownDevice,
      isOwnDevice: true,
      isOnline: device.isRecentlyActive,
      connectionLabel: AppCopy.text(!device.isRecentlyActive
          ? 'uiTargetOpenZapOnDevice'
          : mode != TransferSendMode.remote && sameLocalNetwork
              ? 'uiTargetOnYourWifi'
              : mode == TransferSendMode.local
                  ? 'uiTargetNotFoundNearby'
                  : 'uiTargetOverInternet'),
      onTap: onTap,
      onRemoveTap: onRemoveTap,
    );
  }

  static PickerTarget friend(
    Friend friend, {
    required TransferSendMode mode,
    required VoidCallback onTap,
  }) {
    final displayName = friend.friendDisplayName.trim();
    final email = friend.friendEmail.trim();
    final name = displayName.isNotEmpty
        ? displayName
        : email.isNotEmpty
            ? email.split('@').first
            : AppCopy.text('uiTargetFriendFallback');
    return PickerTarget(
      name: name,
      type: 'phone',
      kind: PickerTargetKind.friend,
      imageUrl: friend.photoUrl,
      initials: name.characters.first.toUpperCase(),
      isOnline: friend.isOnline.value,
      connectionLabel: AppCopy.text(mode == TransferSendMode.local
          ? 'uiTargetNotFoundNearby'
          : friend.isOnline.value
              ? 'uiTargetOverInternet'
              : 'uiTargetOfflineRequest'),
      onTap: onTap,
    );
  }

  static String _deviceType(String name) {
    final lower = name.toLowerCase();
    return lower.contains('windows') ||
            lower.contains('mac') ||
            lower.contains('linux') ||
            lower.contains('desktop') ||
            lower.contains('pc') ||
            lower.contains('laptop')
        ? 'laptop'
        : 'phone';
  }
}
