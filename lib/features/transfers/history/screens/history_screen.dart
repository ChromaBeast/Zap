import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/features/transfers/history/widgets/bulk_action_bar.dart';
import 'package:zap/features/transfers/history/widgets/history_bulk_summary.dart';
import 'package:zap/features/transfers/history/widgets/history_detail_pane.dart';
import 'package:zap/features/transfers/history/widgets/history_header.dart';
import 'package:zap/features/transfers/history/widgets/history_category_chips.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// Desktop split view: the row shown in the detail pane.
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    // Fix H7: consume the search route-arg handoff after the first frame so
    // controller state is never mutated during build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _applySearchHandoff());
  }

  void _applySearchHandoff() {
    final args = Zap.arguments;
    if (args is Map && args['historySearch'] is String) {
      final incoming = (args['historySearch'] as String).trim();
      final controller = ref.read(historyStateProvider);
      if (incoming.isNotEmpty && controller.searchQuery.value != incoming) {
        controller.searchQuery.value = incoming;
      }
    }
  }

  void _confirmDeleteSelected(BuildContext context, int count) {
    // Deleting local files is irreversible; confirm first (same as single-item
    // delete in HistoryItemWidget).
    Zap.dialog(
      AppConfirmDialog(
        icon: LucideIcons.trash,
        titleText: AppCopy.text('ui7beee351'),
        contentText: AppCopy.text('ui91b42fd0', [(count).toString()]),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(),
        primaryLabel: AppCopy.text('ui5797ea6a'),
        primaryDestructive: true,
        onPrimary: () {
          Zap.back();
          ref
              .read(historyStateProvider)
              .removeSelectedEntries(deleteFile: true);
        },
      ),
    );
  }

  Widget _emptyState(HistoryFeatureState controller) {
    // History exists but search/filters hide all of it: say so and offer a
    // way back, unless older rows are still being scanned for matches.
    if (controller.history.isNotEmpty) {
      if (controller.isSearchingOlder.value) {
        return const Center(child: HistorySearchingIndicator());
      }
      return AppEmptyState(
        title: AppCopy.text('uid29421ef'),
        subtitle: AppCopy.text('uic7dd223e'),
        iconData: LucideIcons.search,
        actionLabel: AppCopy.text('ui240d53c9'),
        onAction: controller.clearSearchAndFilters,
      );
    }
    return AppEmptyState(
      title: AppCopy.text('uie7409664'),
      subtitle: AppCopy.text('uifd8a0849'),
      iconData: LucideIcons.rotate_ccw_clock,
      actionLabel: AppCopy.text('ui34f48578'),
      onAction: () =>
          Zap.maybeFind<RemoteShareWorkflow>()?.beginUnifiedSendFlow(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(historyStateProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth >= historySplitBreakpoint) {
              return _buildWide(context, controller);
            }
            return _buildNarrow(context, controller);
          }),
        ),
      ),
    );
  }

  Widget _buildWide(BuildContext context, HistoryFeatureState controller) {
    return AppSignalBuilder(() {
      final history = controller.filteredHistory;
      final bulk = controller.bulkState.value;
      final selected = history.isEmpty
          ? null
          : history.firstWhere((e) => e.id == _selectedId,
              orElse: () => history.first);
      return HistorySplitView(
        header: const HistoryHeader(),
        chips: HistoryCategoryChips(controller: controller),
        list: history.isEmpty
            ? _emptyState(controller)
            : HistoryTimelineList(
                history: history,
                onSelect: (item) => setState(() => _selectedId = item.id),
                selectedId: bulk.enabled ? null : selected?.id,
              ),
        selected: selected,
        detailOverride: bulk.enabled
            ? HistoryBulkSummary(
                count: bulk.ids.length,
                onResend: controller.resendSelectedEntries,
                onRemove: () => controller.removeSelectedEntries(),
                onDelete: () =>
                    _confirmDeleteSelected(context, bulk.ids.length),
              )
            : null,
      );
    });
  }

  Widget _buildNarrow(BuildContext context, HistoryFeatureState controller) {
    return Column(
      children: [
        const ResponsiveContent(
          padding: EdgeInsets.zero,
          child: HistoryHeader(),
        ),
        AppSignalBuilder(() => ResponsiveContent(
              padding: EdgeInsets.zero,
              child: HistoryCategoryChips(controller: controller),
            )),
        Expanded(
          child: Stack(
            children: [
              AppSignalBuilder(() {
                if (controller.filteredHistory.isEmpty) {
                  return ResponsiveContent(child: _emptyState(controller));
                }
                return ResponsiveContent(
                  padding: EdgeInsets.zero,
                  child: HistoryTimelineList(
                    history: controller.filteredHistory,
                  ),
                );
              }),
              AppSignalBuilder(() {
                final bulk = controller.bulkState.value;
                if (!bulk.enabled) return const SizedBox.shrink();
                final count = bulk.ids.length;
                return Align(
                  alignment: Alignment.bottomCenter,
                  child: BulkActionBar(
                    count: count,
                    visible: count > 0,
                    onShare: controller.shareSelectedEntries,
                    onResend: controller.resendSelectedEntries,
                    onRemove: () => controller.removeSelectedEntries(),
                    onDelete: () => _confirmDeleteSelected(context, count),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
