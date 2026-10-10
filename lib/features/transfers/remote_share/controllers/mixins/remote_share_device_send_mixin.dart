part of '../remote_share_workflow.dart';

mixin _RemoteShareDeviceSendMixin
    on _RemoteShareStateMixin, _RemoteShareDirectTransferMixin {
  Future<void> sendFileToDevice(DeviceModel device) async {
    if (!_ensureAuthenticatedForSend()) return;
    final mode = sendMode.value;
    try {
      final result = await FilePicker.pickFiles();
      if (result.isEmpty) return;
      final files = await ShareableFile.fromPlatformFiles(result);
      await Zap.find<SmartTransferCoordinator>().sendToDevice(
        device,
        files,
        mode: mode,
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui9a1e579f'),
        fallbackDetail: AppCopy.text('ui43abdc9'),
      );
    }
  }
}
