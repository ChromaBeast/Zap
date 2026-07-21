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
      HistoryCategory.all => 'All Files',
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
      height: 48,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: HistoryCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = HistoryCategory.values[index];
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
        },
      ),
    );
  }
}
