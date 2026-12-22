import 'package:material_ui/material_ui.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_category_match.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class HistoryCategoryChips extends StatelessWidget {
  final HistoryFeatureState controller;

  const HistoryCategoryChips({
    super.key,
    required this.controller,
  });

  String _getCategoryLabel(HistoryCategory category) {
    return switch (category) {
      HistoryCategory.all => AppCopy.text('ui1ed50feb'),
      HistoryCategory.images => AppCopy.text('ui17ec53cb'),
      HistoryCategory.videos => AppCopy.text('ui63609fed'),
      HistoryCategory.audio => AppCopy.text('uiCategoryMusicAudio'),
      HistoryCategory.documents => AppCopy.text('uiCategoryDocuments'),
      HistoryCategory.archives => AppCopy.text('uiCategoryArchives'),
    };
  }

  /// Figma shows how many files each category holds next to its name.
  String _labelWithCount(HistoryCategory category) {
    final label = _getCategoryLabel(category);
    if (category == HistoryCategory.all) return label;
    final count = controller.history.value
        .where((e) => historyCategoryMatches(e.fileName, category))
        .length;
    return count == 0 ? label : '$label  $count';
  }

  IconData _getCategoryIcon(HistoryCategory category) {
    return switch (category) {
      HistoryCategory.all => LucideIcons.layout_grid,
      HistoryCategory.images => LucideIcons.image,
      HistoryCategory.videos => LucideIcons.video,
      HistoryCategory.audio => LucideIcons.eighth_notes,
      HistoryCategory.documents => LucideIcons.file_text,
      HistoryCategory.archives => LucideIcons.archive,
    };
  }

  @override
  Widget build(BuildContext context) {
    // Nothing to filter until there is at least one history entry.
    if (controller.history.value.isEmpty) return const SizedBox.shrink();
    // Desktop's narrow list pane wraps chips instead of clipping them.
    if (isDesktopTarget) return _wrapped(context);
    return Container(
      // Min-height so chips can grow at larger text scales instead of
      // clipping labels like 'Music & Audio'.
      constraints: const BoxConstraints(minHeight: 48),
      margin: const EdgeInsets.only(bottom: 12),
      // Plain scroll view + Row: unlike a shrinkWrap list this stays valid
      // under the unbounded height the screen's Column provides.
      // Trailing fade signals that more chips scroll into view.
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [Colors.black, Colors.black, Colors.transparent],
          stops: [0, 0.9, 1],
        ).createShader(bounds, textDirection: Directionality.of(context)),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          // Extra end space so the last chip clears the fade at full scroll.
          padding: const EdgeInsetsDirectional.only(start: 16, end: 40),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final category in HistoryCategory.values) ...[
                if (category != HistoryCategory.values.first)
                  const SizedBox(width: 8),
                _categoryChip(context, category),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _wrapped(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      // Start-aligned like the header above it (the Column would centre it).
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in HistoryCategory.values)
              _categoryChip(context, category),
          ],
        ),
      ),
    );
  }

  /// Filter chip: neutral pill, selected = inverted ink (theme-driven).
  Widget _categoryChip(BuildContext context, HistoryCategory category) {
    final isSelected = controller.filterState.value.category == category;
    final fg = isSelected
        ? AppTokens.backgroundFor(context)
        : AppTokens.mutedTextFor(context);
    return ChoiceChip(
      showCheckmark: false,
      avatar: Icon(_getCategoryIcon(category), size: 16, color: fg),
      label: Text(
        _labelWithCount(category),
        style: TextStyle(
          fontFamily: AppTokens.fontFamily,
          fontWeight: FontWeight.w500,
          fontSize: 13,
          color: isSelected ? fg : AppTokens.textFor(context),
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
      selectedColor: AppTokens.textFor(context),
      backgroundColor: AppTokens.cardFor(context),
      elevation: 0,
      pressElevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected
              ? Colors.transparent
              : AppTokens.subtleBorderFor(context),
        ),
      ),
    );
  }
}
