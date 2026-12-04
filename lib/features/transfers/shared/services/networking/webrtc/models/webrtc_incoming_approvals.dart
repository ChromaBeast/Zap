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

  void clear() => _approvals.clear();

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
