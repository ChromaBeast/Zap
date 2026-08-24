import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_completed_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_pending_tile.dart';
import 'package:zap/features/profile/widgets/checklist/checklist_progress_banner.dart';

class ChecklistFirstSetupCard extends StatelessWidget {
  final List<SetupItem> items;
  final VoidCallback onRefresh;
  final VoidCallback onClose;

  const ChecklistFirstSetupCard({
    super.key,
    required this.items,
    required this.onRefresh,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final pendingItems = items.where((item) => !item.complete).toList();
    final completedItems = items.where((item) => item.complete).toList();
    final totalCount = items.length;
    final completeCount = completedItems.length;
    final completion = totalCount > 0 ? completeCount / totalCount : 0.0;

    final cardBg = isDark
        ? AppTokens.surfaceDark.withValues(alpha: 0.3)
        : AppTokens.surface.withValues(alpha: 0.45);
    final borderColor = AppTokens.borderFor(context).withValues(alpha: 0.1);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTokens.r24),
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.all(AppTokens.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          const SizedBox(height: AppTokens.space16),
          ChecklistProgressBanner(
            completion: completion,
            completeCount: completeCount,
            totalCount: totalCount,
          ),
          if (pendingItems.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space20),
            _buildSectionLabel(
              context,
              '${pendingItems.length} step${pendingItems.length == 1 ? '' : 's'} to finish',
            ),
            const SizedBox(height: AppTokens.space12),
            ...pendingItems.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space12),
                  child: ChecklistPendingTile(
                    item: item,
                    onCompleted: onRefresh,
                  ),
                )),
          ],
          if (completedItems.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space16),
            _buildSectionLabel(context, 'Already done'),
            const SizedBox(height: AppTokens.space12),
            ...completedItems.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space12),
                  child: ChecklistCompletedTile(item: item),
                )),
          ],
          const SizedBox(height: AppTokens.space16),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'First setup',
          style: AppTokens.titleLg.copyWith(
            color: AppTokens.textFor(context),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onClose,
            borderRadius: BorderRadius.circular(AppTokens.r8),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTokens.r8),
                border: Border.all(
                  color: AppTokens.borderFor(context).withValues(alpha: 0.15),
                ),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: AppTokens.textFor(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: AppTokens.bodyMd.copyWith(
        color: AppTokens.mutedTextFor(context),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Center(
      child: TextButton.icon(
        onPressed: onClose,
        icon: Icon(
          Icons.close_rounded,
          size: 14,
          color: AppTokens.mutedTextFor(context),
        ),
        label: Text(
          "I'll finish later",
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
