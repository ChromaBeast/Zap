import 'package:flutter/material.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_completed_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_pending_tile.dart';

/// Legacy card widget maintained for backward compatibility.
class ChecklistCard extends StatelessWidget {
  final SetupItem item;
  final bool active;
  final VoidCallback? onCompleted;

  const ChecklistCard({
    super.key,
    required this.item,
    required this.active,
    this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    if (item.complete) {
      return ChecklistCompletedTile(item: item);
    }
    return ChecklistPendingTile(
      item: item,
      onCompleted: onCompleted,
    );
  }
}
