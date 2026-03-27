part of '../remote_share_controller.dart';

mixin _RemoteShareDialogsMixin
    on _RemoteShareStateMixin, _RemoteSharePickerMixin {
  Future<void> showDeviceSelectionDialog() {
    return _showRemoteShareDeviceSelectionDialog(this);
  }

  Future<void> showFriendSelectionDialog() {
    return _showRemoteShareFriendSelectionDialog(this);
  }
}
