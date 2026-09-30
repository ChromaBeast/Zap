part of '../remote_share_workflow.dart';

mixin _RemoteShareFriendSendLookupMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareNudgeMixin {
  Future<void> initiateTransferByEmail(ShareableFile file, String email) async {
    if (sendMode.value == TransferSendMode.local) {
      AppToast.info('Local connection unavailable', detail: 'Select a nearby device on the same Wi-Fi or hotspot, or choose Remote.');
      return;
    }
    try {
      Zap.dialog(const Center(child: AppProgressIndicator()),
          barrierDismissible: false);
      final user = await _requestService.searchUserByEmail(email);
      Zap.back();
      if (user == null) {
        AppToast.error('User with email $email not found');
        return;
      }
      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Zap.isDialogOpen ?? false) Zap.back();
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Failed to resolve user',
        fallbackDetail: 'Check email and connection, then retry.',
      );
    }
  }
}
