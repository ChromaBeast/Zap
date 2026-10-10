import 'package:zap/l10n/app_copy.dart';
part 'transfer_workflow_models_types.dart';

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
