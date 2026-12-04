import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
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
    final pendingItems = items.where((item) => !item.complete).toList();
    final completedItems = items.where((item) => item.complete).toList();
    final totalCount = items.length;
    final completeCount = completedItems.length;
    final completion = totalCount > 0 ? completeCount / totalCount : 0.0;

    return Container(
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          const SizedBox(height: AppTokens.space16 + 2),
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
            const SizedBox(height: AppTokens.space8 + 2),
            ...pendingItems.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space8 + 2),
                  child: ChecklistPendingTile(
                    item: item,
                    onCompleted: onRefresh,
                  ),
                )),
          ],
          if (completedItems.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space20),
            _buildSectionLabel(context, AppCopy.text('uiChecklistAlreadyDone')),
            const SizedBox(height: AppTokens.space8 + 2),
            ...completedItems.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space8 + 2),
                  child: ChecklistCompletedTile(item: item),
                )),
          ],
          const SizedBox(height: AppTokens.space20),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            AppCopy.text('ui3d2097b4'),
            style: AppTokens.displayMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onClose,
            customBorder: const CircleBorder(),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTokens.elevatedFor(context),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppTokens.mutedTextFor(context),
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
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onClose,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.close_rounded,
                size: 14,
                color: AppTokens.mutedTextFor(context),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  AppCopy.text('ui32e60e16'),
                  textAlign: TextAlign.center,
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.mutedTextFor(context),
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
