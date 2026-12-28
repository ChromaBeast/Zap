import 'package:zap/shared/utils/transfer_string_utils.dart';

/// One file the user agreed to receive before its sender connected.
class ApprovedIncomingFile {
  const ApprovedIncomingFile({
    required this.fileName,
    required this.size,
    this.transferId,
  });

  final String fileName;
  final int size;

  /// The sender's id for this file, when the request carried one.
  final String? transferId;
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

  /// Takes back the approval for one transfer, after a cancel. A remote
  /// cancel passes [senderUid] so it only reaches that sender's own files.
  void revokeTransfer(String transferId, {String? senderUid}) {
    _approvals.removeWhere((approval) =>
        approval.file.transferId == transferId &&
        (senderUid == null || approval.senderUid == senderUid));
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
