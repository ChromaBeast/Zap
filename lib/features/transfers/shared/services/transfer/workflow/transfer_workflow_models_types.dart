part of 'transfer_workflow_models.dart';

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
        return AppCopy.text('ui3352afdc');
      case TransferWorkflowStatus.awaitingAcceptance:
        return AppCopy.text('ui383a8dc6');
      case TransferWorkflowStatus.accepted:
        return AppCopy.text('ui41d09a60');
      case TransferWorkflowStatus.connecting:
        return AppCopy.text('ui30e84ec7');
      case TransferWorkflowStatus.transferring:
        return AppCopy.text('uiabc58ffc');
      case TransferWorkflowStatus.recovering:
        return AppCopy.text('uif47b555d');
      case TransferWorkflowStatus.completed:
        return AppCopy.text('uiec88aab2');
      case TransferWorkflowStatus.failed:
        return AppCopy.text('ui5579c3d4');
      case TransferWorkflowStatus.cancelled:
        return AppCopy.text('uia62b09bc');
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
        return AppCopy.text('ui7bfbbbbc');
      case TransferRouteType.relay:
        return AppCopy.text('uibeea5c62');
      case TransferRouteType.nearby:
        return AppCopy.text('ui301a1bca');
      case TransferRouteType.unknown:
        return AppCopy.text('uicc200e59');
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
        return AppCopy.text('ui478d190e');
      case TransferVerificationState.verified:
        return AppCopy.text('uic89721e5');
      case TransferVerificationState.failed:
        return AppCopy.text('uicfc2598b');
      case TransferVerificationState.skipped:
        return AppCopy.text('uife5bd142');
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
