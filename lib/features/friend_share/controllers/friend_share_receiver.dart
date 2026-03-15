part of 'friend_share_controller.dart';

extension FriendShareReceiver on FriendShareController {
  void _watchIncomingRequests() {
    // Use listen() so we do not miss the first emission.
    _requestService.incomingRequests.listen(_handleRequests);
  }

  /// Called when the app is foregrounded after a notification tap.
  void recheckPendingRequests() {
    _handleRequests(_requestService.incomingRequests);
  }

  void _handleRequests(List<Map<String, dynamic>> requests) {
    // If we thought a dialog was active but it is no longer open, reset.
    if (_activeDialogRequestId != null && !(Get.isDialogOpen ?? false)) {
      _activeDialogRequestId = null;
    }

    // Auto-dismiss dialog if the active request is no longer pending.
    final activeId = _activeDialogRequestId;
    if (activeId != null) {
      final stillPending =
          requests.any((r) => r['id'] == activeId && r['status'] == 'pending');
      if (!stillPending) {
        _activeDialogRequestId = null;
        Get.closeAllSnackbars();
        if (Get.isDialogOpen ?? false) Get.back();
      }
    }

    // Show dialog for the first pending request not already handled.
    if (_activeDialogRequestId != null) return;
    for (final req in requests) {
      final id = req['id'] as String?;
      if (id == null || req['status'] != 'pending') continue;
      if (_handledRequestIds.contains(id)) continue;

      final senderUid = req['senderId'] as String?;
      if (senderUid != null) {
        final lastAccepted = _autoAcceptSenders[senderUid];
        if (lastAccepted != null &&
            DateTime.now().difference(lastAccepted).inSeconds <=
                FriendShareController._autoAcceptWindowSeconds) {
          _handledRequestIds.add(id);
          _activeDialogRequestId = id;
          _acceptRequest(req);
          _activeDialogRequestId = null;
          break;
        }
      }

      _activeDialogRequestId = id;
      _showIncomingRequestDialog(req);
      break;
    }
  }

  void _showIncomingRequestDialog(Map<String, dynamic> request) {
    if (Get.isDialogOpen ?? false) return;
    _activeDialogRequestId = request['id'] as String?;

    final files = _parseRequestFiles(request['files']);
    final fileCount = files.isNotEmpty ? files.length : 1;
    final totalSize =
        (request['totalSize'] as int?) ?? (request['fileSize'] as int? ?? 0);
    final sizeMb = (totalSize / (1024 * 1024)).toStringAsFixed(1);
    final summaryName = fileCount > 1
        ? '$fileCount files'
        : (files.isNotEmpty ? files.first.fileName : (request['fileName'] ?? ''));
    final previewNames = files.take(3).map((f) => f.fileName).toList();

    Get.dialog(
      AppDialog(
        titleText: 'Receive File?',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${request['senderName']} wants to send you:'),
            const SizedBox(height: 8),
            Text(summaryName),
            Text('$sizeMb MB'),
            if (fileCount > 1) ...[
              const SizedBox(height: 8),
              for (final name in previewNames)
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              if (fileCount > previewNames.length)
                Text('+${fileCount - previewNames.length} more'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final id = request['id'] as String?;
              if (id != null) _handledRequestIds.add(id);
              _activeDialogRequestId = null;
              _requestService.rejectRequest(request['id']);
              Get.back();
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              final id = request['id'] as String?;
              if (id != null) _handledRequestIds.add(id);
              _activeDialogRequestId = null;
              Get.back();
              _acceptRequest(request);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _acceptRequest(Map<String, dynamic> request) async {
    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error('Device not ready', detail: 'Please try again in a moment.');
      return;
    }

    final files = _parseRequestFiles(request['files']);
    // Pre-authorize so WebRTC skips its own accept dialog.
    if (files.isNotEmpty) {
      _webRTCManager.setAutoAcceptForCount(files.length);
    } else {
      _webRTCManager.setAutoAcceptNext();
    }

    try {
      _telemetry.event(request['id']?.toString() ?? 'unknown', 'accepting');
      await _requestService.acceptRequest(request['id'], deviceId);
    } on FirebaseFunctionsException catch (e) {
      AppToast.error('Accept failed', detail: e.message ?? e.code);
      Get.log('FriendShare: acceptRequest failed: ${e.code} ${e.message}');
      return;
    } catch (e) {
      AppToast.error('Accept failed', detail: e.toString());
      Get.log('FriendShare: acceptRequest failed: $e');
      return;
    }

    final senderUid = request['senderId'] as String?;
    if (senderUid != null) {
      _autoAcceptSenders[senderUid] = DateTime.now();
    }

    if (files.isNotEmpty) {
      for (var i = 0; i < files.length; i += 1) {
        final file = files[i];
        final localId = '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
        _addTransfer(localId, file.fileName, isDownload: true);
        _update(localId, status: 'Waiting for sender...');
        _telemetry.start(localId, type: 'friend_receive', context: {
          'senderUid': senderUid,
          'fileName': file.fileName,
          'fileSize': file.fileSize,
          'batchIndex': i + 1,
          'batchCount': files.length,
        });

        if (senderUid != null && file.senderTransferId != null) {
          _progressService.watchProgress(
            senderUid: senderUid,
            transferId: file.senderTransferId!,
            onProgress: (p) => _update(localId, progress: p),
            onStatus: (s) {
              if (s == 'done') {
                _update(localId, status: 'Completed', progress: 1.0);
                _progressService.cancelWatch(file.senderTransferId!);
                _scheduleCleanup(localId);
                _telemetry.end(localId, 'completed');
              } else if (s == 'cancelled') {
                _update(localId, status: 'Cancelled');
                _progressService.cancelWatch(file.senderTransferId!);
                _scheduleCleanup(localId);
                _telemetry.end(localId, 'cancelled');
              } else {
                _update(localId, status: 'Receiving...');
              }
            },
          );
        } else {
          _update(localId, status: 'Failed: missing sender info');
          _scheduleCleanup(localId);
          _telemetry.end(localId, 'failed',
              data: {'reason': 'missing sender info'});
        }
      }
    } else {
      final transferId = '${DateTime.now().millisecondsSinceEpoch}_recv';
      _addTransfer(transferId, request['fileName'] ?? '', isDownload: true);
      _update(transferId, status: 'Waiting for sender...');
      _telemetry.start(transferId, type: 'friend_receive', context: {
        'senderUid': request['senderId'],
        'fileName': request['fileName'],
        'fileSize': request['fileSize'],
      });

      final senderTransferId = request['senderTransferId'] as String?;
      if (senderUid != null && senderTransferId != null) {
        _progressService.watchProgress(
          senderUid: senderUid,
          transferId: senderTransferId,
          onProgress: (p) => _update(transferId, progress: p),
          onStatus: (s) {
            if (s == 'done') {
              _update(transferId, status: 'Completed', progress: 1.0);
              _progressService.cancelWatch(senderTransferId);
              _scheduleCleanup(transferId);
              _telemetry.end(transferId, 'completed');
            } else if (s == 'cancelled') {
              _update(transferId, status: 'Cancelled');
              _progressService.cancelWatch(senderTransferId);
              _scheduleCleanup(transferId);
              _telemetry.end(transferId, 'cancelled');
            } else {
              _update(transferId, status: 'Receiving...');
            }
          },
        );
      } else {
        _update(transferId, status: 'Failed: missing sender info');
        _scheduleCleanup(transferId);
        _telemetry.end(transferId, 'failed',
            data: {'reason': 'missing sender info'});
      }
    }

    AppToast.info('Waiting for connection...', detail: 'Transfer accepted');
  }

  List<_IncomingFileDescriptor> _parseRequestFiles(dynamic raw) {
    if (raw == null) return [];
    final items = <_IncomingFileDescriptor>[];

    List<dynamic> rawList;
    if (raw is List) {
      rawList = raw;
    } else if (raw is Map) {
      rawList = raw.values.toList();
    } else {
      return items;
    }

    for (final item in rawList) {
      if (item is Map) {
        final map = item.map((key, value) => MapEntry(key.toString(), value));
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
