import 'package:zap/shared/utils/transfer_string_utils.dart';

/// One file the user agreed to receive before its sender connected.
class ApprovedIncomingFile {
  const ApprovedIncomingFile({
    required this.fileName,
    required this.size,
    this.transferId,
    this.rowId,
  });

  final String fileName;
  final int size;

  /// The sender's id for this file, when the request carried one.
  final String? transferId;

  /// What this device calls the file when [transferId] is missing, so that
  /// cancelling its row finds this approval.
  final String? rowId;
}

/// Files the user approved in a transfer request, each accepted once.
///
/// Incoming metadata is auto-accepted only when it matches an approved file
/// by sender, transfer id, name and size, so an approval for one file never
/// lets a different file, or a different sender, through.
class WebRTCIncomingApprovals {
  WebRTCIncomingApprovals({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const Duration lifetime = Duration(minutes: 30);

  final DateTime Function() _clock;
  final List<_Approval> _approvals = [];

  bool get isEmpty {
    _dropExpired();
    return _approvals.isEmpty;
  }

  void approve(Iterable<ApprovedIncomingFile> files, {String? senderUid}) {
    final expiresAt = _clock().add(lifetime);
    for (final file in files) {
      _approvals.add(_Approval(file, senderUid, expiresAt));
    }
  }

  /// Whether [senderUid] still has an approved file waiting.
  bool hasSender(String senderUid) {
    _dropExpired();
    return _approvals.any((approval) => approval.senderUid == senderUid);
  }

  /// Whether [senderUid] may still send the file it calls [transferId].
  bool covers({required String? senderUid, required String transferId}) {
    _dropExpired();
    return _approvals.any((approval) =>
        approval.file.transferId == transferId &&
        (approval.senderUid == null || approval.senderUid == senderUid));
  }

  /// Takes back the approval for one transfer, after the user cancelled it.
  void revokeTransfer(String transferId) {
    _approvals.removeWhere((approval) =>
        approval.file.transferId == transferId ||
        approval.file.rowId == transferId);
  }

  /// Takes back the approval for one transfer, after [senderUid] cancelled it.
  /// Reaches exactly what [covers] reports for that sender.
  void revokeFromSender(String transferId, {required String? senderUid}) {
    _approvals.removeWhere((approval) =>
        approval.file.transferId == transferId &&
        (approval.senderUid == null || approval.senderUid == senderUid));
  }

  /// Takes back what [approve] added for [files], after the accept failed.
  void revoke(Iterable<ApprovedIncomingFile> files, {String? senderUid}) {
    for (final file in files) {
      final index = _approvals.lastIndexWhere((approval) =>
          approval.senderUid == senderUid &&
          approval.file.transferId == file.transferId &&
          approval.file.fileName == file.fileName &&
          approval.file.size == file.size);
      if (index >= 0) _approvals.removeAt(index);
    }
  }

  /// Removes and reports the approval this metadata matches, if any.
  bool take({
    required String? senderUid,
    required String? transferId,
    required String fileName,
    required int size,
  }) {
    _dropExpired();
    final name = TransferStringUtils.sanitizeFilename(fileName);
    final index = _approvals.indexWhere((approval) {
      final file = approval.file;
      if (approval.senderUid != null && approval.senderUid != senderUid) {
        return false;
      }
      if (file.transferId != null && file.transferId != transferId) {
        return false;
      }
      return file.size == size &&
          TransferStringUtils.sanitizeFilename(file.fileName) == name;
    });
    if (index < 0) return false;
    _approvals.removeAt(index);
    return true;
  }

  void _dropExpired() {
    final now = _clock();
    _approvals.removeWhere((approval) => !now.isBefore(approval.expiresAt));
  }
}

class _Approval {
  const _Approval(this.file, this.senderUid, this.expiresAt);

  final ApprovedIncomingFile file;
  final String? senderUid;
  final DateTime expiresAt;
}
