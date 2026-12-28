import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_avatar.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/models/device_model.dart';
import 'device_picker_card.dart';

/// The one short status a recipient row shows under its name. The icon or
/// avatar already says whether it is a device or a friend.
enum RecipientStatus {
  onYourWifi('uiTargetOnYourWifi'),
  nearby('ui301a1bca'), // Nearby
  overInternet('uiTargetOverInternet'),
  notNearby('uiTargetNotNearby'),
  offline('uic47c37c8'); // Offline

  const RecipientStatus(this._key);
  final String _key;

  String get label => AppCopy.text(_key);
}

/// Picks the single most useful fact about how a recipient will be reached.
/// [sameLocalNetwork] means it is on this device's Wi-Fi; for a nearby peer,
/// that it has a LAN address rather than a native (Bluetooth/Wi-Fi Direct)
/// link.
RecipientStatus recipientStatus({
  required PickerTargetKind kind,
  required bool online,
  TransferSendMode mode = TransferSendMode.auto,
  bool sameLocalNetwork = false,
}) {
  if (kind == PickerTargetKind.nearby) {
    return sameLocalNetwork
        ? RecipientStatus.onYourWifi
        : RecipientStatus.nearby;
  }
  if (!online) return RecipientStatus.offline;
  if (kind == PickerTargetKind.ownDevice &&
      sameLocalNetwork &&
      mode != TransferSendMode.remote) {
    return RecipientStatus.onYourWifi;
  }
  return mode == TransferSendMode.local
      ? RecipientStatus.notNearby
      : RecipientStatus.overInternet;
}

/// Presentation shared by the home recipient list and the send sheet.
abstract final class DevicePickerTargets {
  /// A nearby peer. Its name is its own claim, so the row says so.
  static PickerTarget nearby(LocalNearbyPeer peer,
      {required VoidCallback onTap}) {
    final status = recipientStatus(
      kind: PickerTargetKind.nearby,
      online: true,
      // Native links use an endpoint id, not a network address.
      sameLocalNetwork:
          peer.address.isNotEmpty && peer.publicKey != 'nearby-native',
    );
    final name = peer.displayName.trim();
    return PickerTarget(
      name: name.isEmpty ? AppCopy.text('uiTargetNearbyDevice') : name,
      type: _deviceType(name),
      kind: PickerTargetKind.nearby,
      isOnline: true,
      connectionLabel: '${status.label} · ${AppCopy.text('ui478d190e')}',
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
      connectionLabel: recipientStatus(
        kind: PickerTargetKind.ownDevice,
        online: device.isRecentlyActive,
        mode: mode,
        sameLocalNetwork: sameLocalNetwork,
      ).label,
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
      initials: avatarInitials(name),
      isOnline: friend.isOnline.value,
      connectionLabel: recipientStatus(
        kind: PickerTargetKind.friend,
        online: friend.isOnline.value,
        mode: mode,
      ).label,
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
