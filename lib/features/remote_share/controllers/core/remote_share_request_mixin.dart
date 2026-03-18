part of '../remote_share_controller.dart';

mixin _RemoteShareRequestMixin on _RemoteShareStateMixin {
  /// Attempts to open the incoming request dialog if any pending requests exist.
  /// Returns true if a dialog was triggered.
  bool promptIncomingRequestDialog() {
    final requests = _requestService.incomingRequests;
    if (requests.isEmpty) return false;

    // If we thought a dialog was active but it is no longer open, reset.
    if (_activeDialogRequestId != null && !(Get.isDialogOpen ?? false)) {
      _activeDialogRequestId = null;
    }

    for (final req in requests) {
      final id = req['id'] as String?;
      if (id == null || req['status'] != 'pending') continue;
      if (_shownRequestIds.contains(id)) continue;
      if (_showRequestDialog(req)) return true;
    }

    return _activeDialogRequestId != null;
  }

  void _initIncomingRequestListener() {
    if (Get.isRegistered<FriendShareController>()) return;
    ever(_requestService.incomingRequests,
        (List<Map<String, dynamic>> requests) {
      final activeId = _activeDialogRequestId;
      if (activeId != null) {
        final stillPending = requests
            .any((r) => r['id'] == activeId && r['status'] == 'pending');
        if (!stillPending) {
          _activeDialogRequestId = null;
          Get.closeAllSnackbars();
          if (Get.isDialogOpen ?? false) Get.back();
        }
      }
      if (requests.isEmpty) return;
      for (final req in requests) {
        final id = req['id'] as String?;
        if (id == null || req['status'] != 'pending') continue;
        if (_shownRequestIds.contains(id)) continue;
        if (_showRequestDialog(req)) break;
      }
    });
  }

  /// Shows the incoming request dialog. Returns true if shown, false if another
  /// dialog is already open (request stays in queue and will retry).
  bool _showRequestDialog(Map<String, dynamic> request) {
    if (Get.isDialogOpen ?? false) return false;
    _shownRequestIds.add(request['id'] as String);
    _activeDialogRequestId = request['id'] as String?;

    final files = _parseRequestFiles(request['files']);
    final fileCount = files.isNotEmpty ? files.length : 1;
    final totalSize =
        (request['totalSize'] as int?) ?? (request['fileSize'] as int? ?? 0);
    final sizeMb = (totalSize / (1024 * 1024)).toStringAsFixed(1);
    final summaryName = fileCount > 1
        ? '$fileCount files'
        : (files.isNotEmpty
            ? files.first.fileName
            : (request['fileName'] ?? ''));
    final previewNames = files.take(3).map((f) => f.fileName).toList();
    final senderName = (request['senderName'] as String?) ?? 'Someone';

    Get.dialog(
      TransferAcceptDialog(
        titleText: 'Receive File?',
        senderLabel: '$senderName wants to send you:',
        summaryName: summaryName,
        sizeLabel: '$sizeMb MB',
        previewNames: previewNames,
        remainingCount: fileCount > previewNames.length
            ? fileCount - previewNames.length
            : null,
        onReject: () {
          _activeDialogRequestId = null;
          _telemetry.event(request['id'], 'incoming_request_rejected');
          _requestService.rejectRequest(request['id']);
          promptIncomingRequestDialog();
        },
        onAccept: () {
          _activeDialogRequestId = null;
          _telemetry.event(request['id'], 'incoming_request_accepted');
          _acceptRequest(request);
          promptIncomingRequestDialog();
        },
      ),
      barrierDismissible: false,
    );
    return true;
  }

  Future<void> _acceptRequest(Map<String, dynamic> request) async {
    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error('Device not ready',
          detail: 'Please try again in a moment.');
      return;
    }

    final files = _parseRequestFiles(request['files']);
    if (files.isNotEmpty) {
      _webRTCManager.setAutoAcceptForCount(files.length);
    } else {
      _webRTCManager.setAutoAcceptNext();
    }
    _telemetry.event(request['id'], 'incoming_request_accept_started', data: {
      'deviceId': deviceId,
      'fileCount': files.isNotEmpty ? files.length : 1,
    });

    try {
      await _requestService.acceptRequest(request['id'], deviceId);
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        AppToast.info('Request already handled',
            detail: 'Another device accepted or rejected it.');
        return;
      }
      AppToast.error('Accept failed', detail: e.message ?? e.code);
      Get.log('acceptRequest failed: ${e.code} ${e.message}');
      return;
    } catch (e) {
      AppToast.error('Accept failed', detail: e.toString());
      Get.log('acceptRequest failed: $e');
      return;
    }

    if (files.isNotEmpty) {
      for (var i = 0; i < files.length; i++) {
        final file = files[i];
        final transferId = file.senderTransferId ??
            '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
        _currentTransferId ??= transferId;
        _addTransfer({
          'id': transferId,
          'fileName': file.fileName,
          'status': 'Waiting for sender...',
          'progress': 0.0,
          'isDownload': true,
          'detail': null,
        });
      }
    } else {
      final transferId = (request['senderTransferId'] as String?) ??
          DateTime.now().millisecondsSinceEpoch.toString();
      _currentTransferId = transferId;
      _addTransfer({
        'id': transferId,
        'fileName': request['fileName'],
        'status': 'Waiting for sender...',
        'progress': 0.0,
        'isDownload': true,
        'detail': null,
      });
    }
    AppToast.info('Waiting for connection...', detail: 'Transfer accepted');
  }

  List<_IncomingFileDescriptor> _parseRequestFiles(dynamic raw) {
    if (raw == null) return [];
    List<dynamic> rawList;
    if (raw is List) {
      rawList = raw;
    } else if (raw is Map) {
      rawList = raw.values.toList();
    } else {
      return [];
    }
    final items = <_IncomingFileDescriptor>[];
    for (final item in rawList) {
      if (item is Map) {
        final map = item.map((k, v) => MapEntry(k.toString(), v));
        final name = map['fileName'] as String?;
        final size = (map['fileSize'] as num?)?.toInt();
        final senderTransferId = map['senderTransferId'] as String?;
        if (name != null && size != null) {
          items.add(_IncomingFileDescriptor(
            fileName: name,
            fileSize: size,
            senderTransferId: senderTransferId,
          ));
        }
      }
    }
    return items;
  }
}
