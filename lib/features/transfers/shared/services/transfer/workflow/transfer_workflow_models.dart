enum TransferWorkflowStatus {
  pending,
  awaitingAcceptance,
  accepted,
  connecting,
  transferring,
  recovering,
  completed,
  failed,
  cancelled,
}

extension TransferWorkflowStatusCodec on TransferWorkflowStatus {
  String get wireName {
    switch (this) {
      case TransferWorkflowStatus.pending:
        return 'pending';
      case TransferWorkflowStatus.awaitingAcceptance:
        return 'awaiting-acceptance';
      case TransferWorkflowStatus.accepted:
        return 'accepted';
      case TransferWorkflowStatus.connecting:
        return 'connecting';
      case TransferWorkflowStatus.transferring:
        return 'transferring';
      case TransferWorkflowStatus.recovering:
        return 'recovering';
      case TransferWorkflowStatus.completed:
        return 'done';
      case TransferWorkflowStatus.failed:
        return 'failed';
      case TransferWorkflowStatus.cancelled:
        return 'cancelled';
    }
  }

  String get label {
    switch (this) {
      case TransferWorkflowStatus.pending:
        return 'Pending';
      case TransferWorkflowStatus.awaitingAcceptance:
        return 'Awaiting acceptance';
      case TransferWorkflowStatus.accepted:
        return 'Accepted';
      case TransferWorkflowStatus.connecting:
        return 'Connecting';
      case TransferWorkflowStatus.transferring:
        return 'Transferring';
      case TransferWorkflowStatus.recovering:
        return 'Recovering';
      case TransferWorkflowStatus.completed:
        return 'Completed';
      case TransferWorkflowStatus.failed:
        return 'Failed';
      case TransferWorkflowStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get isTerminal {
    switch (this) {
      case TransferWorkflowStatus.completed:
      case TransferWorkflowStatus.failed:
      case TransferWorkflowStatus.cancelled:
        return true;
      case TransferWorkflowStatus.pending:
      case TransferWorkflowStatus.awaitingAcceptance:
      case TransferWorkflowStatus.accepted:
      case TransferWorkflowStatus.connecting:
      case TransferWorkflowStatus.transferring:
      case TransferWorkflowStatus.recovering:
        return false;
    }
  }

  static TransferWorkflowStatus? fromWireName(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'pending':
        return TransferWorkflowStatus.pending;
      case 'awaiting-acceptance':
      case 'waiting':
      case 'waiting for acceptance':
        return TransferWorkflowStatus.awaitingAcceptance;
      case 'accepted':
        return TransferWorkflowStatus.accepted;
      case 'connecting':
        return TransferWorkflowStatus.connecting;
      case 'transferring':
        return TransferWorkflowStatus.transferring;
      case 'recovering':
        return TransferWorkflowStatus.recovering;
      case 'done':
      case 'completed':
        return TransferWorkflowStatus.completed;
      case 'failed':
        return TransferWorkflowStatus.failed;
      case 'cancelled':
      case 'canceled':
        return TransferWorkflowStatus.cancelled;
      default:
        return null;
    }
  }
}

enum TransferAuthorizationModeValue {
  unknown,
  self,
  friends,
  nearby,
}

extension TransferAuthorizationModeValueCodec
    on TransferAuthorizationModeValue {
  String get wireName => name;

  static TransferAuthorizationModeValue fromWireName(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'self':
        return TransferAuthorizationModeValue.self;
      case 'friends':
        return TransferAuthorizationModeValue.friends;
      case 'nearby':
        return TransferAuthorizationModeValue.nearby;
      case 'unknown':
      default:
        return TransferAuthorizationModeValue.unknown;
    }
  }
}

enum TransferRouteType {
  direct,
  relay,
  nearby,
  unknown,
}

extension TransferRouteTypePresentation on TransferRouteType {
  String get label {
    switch (this) {
      case TransferRouteType.direct:
        return 'Direct';
      case TransferRouteType.relay:
        return 'Relay';
      case TransferRouteType.nearby:
        return 'Nearby';
      case TransferRouteType.unknown:
        return 'Unknown';
    }
  }
}

enum TransferVerificationState {
  none,
  verified,
  failed,
  skipped,
}

extension TransferVerificationStatePresentation on TransferVerificationState {
  String get label {
    switch (this) {
      case TransferVerificationState.none:
        return 'Not verified';
      case TransferVerificationState.verified:
        return 'Verified';
      case TransferVerificationState.failed:
        return 'Verification failed';
      case TransferVerificationState.skipped:
        return 'Verification skipped';
    }
  }

  bool get isVerified => this == TransferVerificationState.verified;
}

enum TransferTargetKind {
  device,
  friend,
  nearby,
  unknown,
}

class TransferProof {
  const TransferProof({
    this.routeType = TransferRouteType.unknown,
    this.encrypted = false,
    this.verificationState = TransferVerificationState.none,
    this.authorizationMode = TransferAuthorizationModeValue.unknown,
    this.senderLabel,
    this.receiverLabel,
    this.savedPath,
    this.sourcePath,
    this.startedAt,
    this.completedAt,
  });

  final TransferRouteType routeType;
  final bool encrypted;
  final TransferVerificationState verificationState;
  final TransferAuthorizationModeValue authorizationMode;
  final String? senderLabel;
  final String? receiverLabel;
  final String? savedPath;
  final String? sourcePath;
  final DateTime? startedAt;
  final DateTime? completedAt;

  bool get isVerified => verificationState.isVerified;
  String get routeLabel => routeType.label;
}

class TransferWorkflowSnapshot {
  const TransferWorkflowSnapshot({
    required this.status,
    this.transferId,
    this.batchId,
    this.targetKind = TransferTargetKind.unknown,
    this.targetUid,
    this.targetDeviceId,
    this.sourceDeviceId,
    this.proof = const TransferProof(),
  });

  final TransferWorkflowStatus status;
  final String? transferId;
  final String? batchId;
  final TransferTargetKind targetKind;
  final String? targetUid;
  final String? targetDeviceId;
  final String? sourceDeviceId;
  final TransferProof proof;
}
