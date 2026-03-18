part of '../local_share_controller.dart';

mixin _LocalShareReceiverMixin on _LocalShareStateMixin {
  void _showAcceptDialog(
      String fileName, String deviceId, int size, String transferId) {
    _addTransfer(transferId, fileName, isDownload: true);

    final sizeMb = (size / (1024 * 1024)).toStringAsFixed(2);
    Get.dialog(
      TransferAcceptDialog(
        titleText: 'Incoming File',
        senderLabel: 'Device: $deviceId',
        summaryName: fileName,
        sizeLabel: '$sizeMb MB',
        onAccept: () {
          _webRTCManager.acceptIncomingTransfer();
          _update(transferId, status: 'Downloading...');
          AppToast.loading('Downloading $fileName...');
        },
        onReject: () {
          _webRTCManager.rejectIncomingTransfer();
          _update(transferId, status: 'Rejected');
          _scheduleCleanup(transferId);
        },
      ),
      barrierDismissible: false,
    );
  }
}
