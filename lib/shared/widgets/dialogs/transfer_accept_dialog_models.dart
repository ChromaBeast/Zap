import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

class TransferAcceptFileOption {
  const TransferAcceptFileOption({
    required this.id,
    required this.name,
    required this.size,
    this.relativePath,
    this.sha256,
    this.initiallySelected = true,
  });

  final String id;
  final String name;
  final int size;
  final String? relativePath;
  final String? sha256;
  final bool initiallySelected;
}

class TransferAcceptDecision {
  const TransferAcceptDecision({
    required this.acceptedFileIds,
    required this.destinationDirectory,
    required this.duplicatePolicy,
    this.rememberSenderTrust = false,
  });

  final List<String> acceptedFileIds;
  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final bool rememberSenderTrust;
}
