part of '../remote_share_workflow.dart';

mixin _RemoteShareFriendSendLookupMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareNudgeMixin {
  Future<void> initiateTransferByEmail(ShareableFile file, String email) async {
    try {
      AppResources.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);
      final user = await _requestService.searchUserByEmail(email);
      AppResources.back();
      if (user == null) {
        AppToast.error('User with email $email not found');
        return;
      }
      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (AppResources.isDialogOpen ?? false) AppResources.back();
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Failed to resolve user',
        fallbackDetail: 'Check email and connection, then retry.',
      );
    }
  }
}
