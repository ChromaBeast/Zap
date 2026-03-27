part of 'transfer_automation_service.dart';

class AutoReceivePlan {
  const AutoReceivePlan({
    required this.destinationDirectory,
    required this.autoAccept,
    this.rule,
  });

  final String destinationDirectory;
  final bool autoAccept;
  final AutomationRule? rule;
}
