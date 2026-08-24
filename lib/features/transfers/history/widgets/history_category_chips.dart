import 'package:flutter/material.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/core/theme/app_tokens.dart';

class HistoryCategoryChips extends StatelessWidget {
  final HistoryFeatureState controller;

  const HistoryCategoryChips({
    super.key,
    required this.controller,
  });

  String _getCategoryLabel(HistoryCategory category) {
    return switch (category) {
      HistoryCategory.all => 'All files',
      HistoryCategory.images => 'Photos',
      HistoryCategory.videos => 'Videos',
      HistoryCategory.audio => 'Music & Audio',
      HistoryCategory.documents => 'Documents',
      HistoryCategory.archives => 'Archives',
    };
  }

  IconData _getCategoryIcon(HistoryCategory category) {
    return switch (category) {
      HistoryCategory.all => Icons.grid_view_rounded,
      HistoryCategory.images => Icons.image_rounded,
      HistoryCategory.videos => Icons.videocam_rounded,
      HistoryCategory.audio => Icons.audiotrack_rounded,
      HistoryCategory.documents => Icons.description_rounded,
      HistoryCategory.archives => Icons.inventory_2_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      // Min-height so chips can grow at larger text scales instead of
      // clipping labels like 'Music & Audio'.
      constraints: const BoxConstraints(minHeight: 48),
      margin: const EdgeInsets.only(bottom: 12),
      // Plain scroll view + Row: unlike a shrinkWrap list this stays valid
      // under the unbounded height the screen's Column provides.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final category in HistoryCategory.values) ...[
              if (category != HistoryCategory.values.first)
                const SizedBox(width: 8),
              _categoryChip(theme, category),
            ],
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(ThemeData theme, HistoryCategory category) {
    final isSelected = controller.filterState.value.category == category;
    return ChoiceChip(
      showCheckmark: false,
      avatar: Icon(
        _getCategoryIcon(category),
        size: 16,
        color: isSelected ? Colors.white : theme.colorScheme.onSurface.withValues(alpha: 0.6),
      ),
      label: Text(
        _getCategoryLabel(category),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13,
          color: isSelected ? Colors.white : theme.colorScheme.onSurface.withValues(alpha: 0.8),
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          controller.updateFilters(
            controller.filterState.value.copyWith(category: category),
          );
        }
      },
      selectedColor: AppTokens.signalBlue,
      backgroundColor: theme.cardColor,
      elevation: 0,
      pressElevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected
              ? Colors.transparent
              : theme.dividerColor.withValues(alpha: 0.08),
        ),
      ),
    );
  }
}
