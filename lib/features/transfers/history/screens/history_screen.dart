import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/history/widgets/analytics_card.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/state/app_runtime.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_handleTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabChanged() {
    if (_tabController.indexIsChanging) return;
    final controller = ref.read(historyStateProvider);
    final nextFilter = switch (_tabController.index) {
      1 => controller.filterState.value.copyWith(
          direction: HistoryDirectionFilter.sent,
          status: HistoryStatusFilter.all,
        ),
      2 => controller.filterState.value.copyWith(
          direction: HistoryDirectionFilter.received,
          status: HistoryStatusFilter.all,
        ),
      3 => controller.filterState.value.copyWith(
          direction: HistoryDirectionFilter.all,
          status: HistoryStatusFilter.failed,
        ),
      _ => controller.filterState.value.copyWith(
          direction: HistoryDirectionFilter.all,
          status: HistoryStatusFilter.all,
        ),
    };
    controller.updateFilters(nextFilter);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(historyStateProvider);

    return AppSignalBuilder(() {
      final historyList = controller.filteredHistory;
      final bulk = controller.bulkState.value;
      final showBulk = bulk.enabled && bulk.ids.isNotEmpty;

      return ZapScaffold(
        ambient: AmbientMode.breathe,
        ambientColor: ZapTokens.signalGreen,
        padding: EdgeInsets.zero,
        safeArea: false,
        appBar: ZapAppBar(
          titleText: 'History',
          actions: [
            ZapIconButton(
              icon: LucideIcons.trash2,
              onTap: controller.clearHistory,
            ),
            const SizedBox(width: ZapTokens.space12),
          ],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: ZapEntranceStagger(
                      delay: Duration.zero,
                      child: AnalyticsCard(history: historyList),
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SliverTabBarDelegate(
                      child: ZapTabBar(
                        controller: _tabController,
                        tabs: const ['All', 'Sent', 'Received', 'Failed'],
                      ),
                    ),
                  ),
                  if (historyList.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: ZapEmptyState(
                        title: 'No transfers found',
                        subtitle: 'No items match your filter criteria.',
                      ),
                    )
                  else
                    SliverFillRemaining(
                      child: HistoryTimelineList(history: historyList),
                    ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _BulkActionBar(
                  count: bulk.ids.length,
                  visible: showBulk,
                  onResend: controller.resendSelectedEntries,
                  onRemove: () => controller.removeSelectedEntries(deleteFile: false),
                  onDelete: () => controller.removeSelectedEntries(deleteFile: true),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverTabBarDelegate({required this.child});

  @override
  double get minExtent => 64.0;
  @override
  double get maxExtent => 64.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: ZapTokens.backgroundFor(context),
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20, vertical: ZapTokens.space8),
      alignment: Alignment.center,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) => false;
}

class _BulkActionBar extends StatelessWidget {
  final int count;
  final bool visible;
  final VoidCallback onResend;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  const _BulkActionBar({
    required this.count,
    required this.visible,
    required this.onResend,
    required this.onRemove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 1.5),
      duration: ZapMotion.normal,
      curve: ZapMotion.spring,
      child: Padding(
        padding: const EdgeInsets.all(ZapTokens.space16),
        child: ZapCard(
          elevated: true,
          borderRadius: ZapTokens.r20,
          child: Row(
            children: [
              Text(
                '$count selected',
                style: ZapTokens.titleMd.copyWith(
                  color: ZapTokens.textFor(context),
                ),
              ),
              const Spacer(),
              ZapIconButton(
                icon: LucideIcons.rotateCcw,
                onTap: onResend,
              ),
              const SizedBox(width: ZapTokens.space8),
              ZapIconButton(
                icon: LucideIcons.trash2,
                onTap: onRemove,
              ),
              const SizedBox(width: ZapTokens.space8),
              ZapIconButton(
                icon: LucideIcons.fileX2,
                onTap: onDelete,
                glow: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
