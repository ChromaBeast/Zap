import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list_rows.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

/// Distance from the end of the list at which the next page is requested.
const double historyLoadMoreExtent = 800;

class HistoryTimelineList extends StatelessWidget {
  final List<TransferHistoryTableData> history;

  /// Desktop split view: row taps select for the detail pane.
  final ValueChanged<TransferHistoryTableData>? onSelect;
  final String? selectedId;

  const HistoryTimelineList({
    super.key,
    required this.history,
    this.onSelect,
    this.selectedId,
  });

  bool _onScroll(HistoryFeatureState controller, ScrollNotification note) {
    if (note.metrics.axis == Axis.vertical &&
        note.metrics.extentAfter < historyLoadMoreExtent &&
        controller.hasMoreHistory) {
      unawaited(controller.loadMoreHistory());
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<HistoryFeatureState>();
    final rows = buildHistoryTimelineRows(
      history: history,
      controller: controller,
      onSelect: onSelect,
      selectedId: selectedId,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: appContentMaxWidth(constraints.maxWidth),
            ),
            child: NotificationListener<ScrollNotification>(
              onNotification: (note) => _onScroll(controller, note),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                itemCount: rows.length + 1,
                itemBuilder: (context, index) {
                  if (index == rows.length) {
                    return HistoryLoadingFooter(controller: controller);
                  }
                  return rows[index].build(context);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shows progress while older pages load or a search scans older history.
class HistoryLoadingFooter extends StatelessWidget {
  const HistoryLoadingFooter({super.key, required this.controller});

  final HistoryFeatureState controller;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final searching = controller.isSearchingOlder.value;
      final loading = controller.isLoadingMore.value;
      if (!searching && !loading) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space16),
        child: HistorySearchingIndicator(showLabel: searching),
      );
    });
  }
}

/// Small spinner, optionally with "Searching older transfers…".
class HistorySearchingIndicator extends StatelessWidget {
  const HistorySearchingIndicator({super.key, this.showLabel = true});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        if (showLabel) ...[
          const SizedBox(width: AppTokens.space8),
          Flexible(
            child: Text(
              AppCopy.text('ui4c107cc7'),
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
