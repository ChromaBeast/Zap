part of '../remote_share_workflow.dart';

mixin _RemoteShareFriendSendLookupMixin
    on
        _RemoteShareStateMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareNudgeMixin {
  Future<void> initiateTransferByEmail(ShareableFile file, String email) async {
    if (sendMode.value == TransferSendMode.local) {
      AppToast.info(AppCopy.text('ui6d441aba'),
          detail: AppCopy.text('ui9620257b'));
      return;
    }
    try {
      Zap.dialog(const Center(child: AppProgressIndicator()),
          barrierDismissible: false);
      final user = await _requestService.searchUserByEmail(email);
      Zap.back();
      if (user == null) {
        AppToast.error(AppCopy.text('ui6e664a47', [(email).toString()]));
        return;
      }
      await initiateUserTransfer(file, user['uid']!);
    } catch (e) {
      if (Zap.isDialogOpen ?? false) Zap.back();
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui4593fae8'),
        fallbackDetail: AppCopy.text('ui6631dde3'),
      );
    }
  }
}
