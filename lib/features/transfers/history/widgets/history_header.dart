import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';

class HistoryHeader extends ConsumerWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final borderColor = theme.dividerColor.withValues(alpha: 0.72);
    final mutedColor = theme.colorScheme.onSurface.withValues(alpha: 0.5);

    return CustomAppBar(
      title: 'History',
      actions: [
        AppSignalBuilder(() {
          final bulk = controller.bulkState.value;
          return TextButton.icon(
            onPressed: () => controller.toggleBulkSelectionMode(),
            icon: Icon(
              bulk.enabled
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
            ),
            label: Text(bulk.enabled ? 'Done' : 'Select'),
          );
        }),
        AppSignalBuilder(() {
          final filters = controller.filterState.value;
          final isFiltered = filters.direction != HistoryDirectionFilter.all ||
              filters.status != HistoryStatusFilter.all ||
              filters.route.trim().isNotEmpty ||
              filters.from != null ||
              filters.to != null;
          return TextButton.icon(
            onPressed: () => _showFilterSheet(context, controller),
            icon:
                Icon(isFiltered ? Icons.filter_alt : Icons.filter_alt_outlined),
            label: const Text('Filter'),
          );
        }),
        TextButton.icon(
          onPressed: () => _confirmClearHistory(context, controller),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.errorColor,
            backgroundColor: AppTheme.errorColor.withValues(alpha: 0.08),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            minimumSize: const Size(0, 44),
          ),
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('Clear'),
        ),
      ],
      bottomSpacing: 16,
      bottom: Container(
        decoration: BoxDecoration(
          color: cardColor.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
          border: Border.all(color: borderColor),
        ),
        child: TextField(
          onChanged: (value) => controller.searchQuery.value = value,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Search transfers',
            filled: false,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: mutedColor,
            ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ),
      ),
    );
  }

  Future<void> _showFilterSheet(
    BuildContext context,
    HistoryFeatureState controller,
  ) async {
    final current = controller.filterState.value;
    HistoryDirectionFilter direction = current.direction;
    HistoryStatusFilter status = current.status;
    final routeController = TextEditingController(text: current.route);
    DateTime? from = current.from;
    DateTime? to = current.to;

    try {
      await AppResources.bottomSheet(
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Direction'),
                  Wrap(
                    spacing: 8,
                    children: HistoryDirectionFilter.values.map((item) {
                      return ChoiceChip(
                        label: Text(item.name),
                        selected: direction == item,
                        onSelected: (_) => setState(() => direction = item),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  const Text('Status'),
                  Wrap(
                    spacing: 8,
                    children: HistoryStatusFilter.values.map((item) {
                      return ChoiceChip(
                        label: Text(item.name),
                        selected: status == item,
                        onSelected: (_) => setState(() => status = item),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: routeController,
                    decoration: const InputDecoration(
                      labelText: 'Route contains',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final selected = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                              initialDate: from ?? DateTime.now(),
                            );
                            if (selected == null) return;
                            setState(() => from = selected);
                          },
                          child: Text(
                            from == null
                                ? 'From Date'
                                : 'From ${DateFormat.yMMMd().format(from!)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final selected = await showDatePicker(
                              context: context,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                              initialDate: to ?? DateTime.now(),
                            );
                            if (selected == null) return;
                            setState(() => to = selected);
                          },
                          child: Text(
                            to == null
                                ? 'To Date'
                                : 'To ${DateFormat.yMMMd().format(to!)}',
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (from != null || to != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setState(() {
                          from = null;
                          to = null;
                        }),
                        icon: const Icon(Icons.clear_rounded),
                        label: const Text('Clear dates'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            controller.clearFilters();
                            AppResources.back();
                          },
                          child: const Text('Clear'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            controller.updateFilters(
                              current.copyWith(
                                direction: direction,
                                status: status,
                                route: routeController.text.trim(),
                                from: from,
                                to: to == null
                                    ? null
                                    : DateTime(
                                        to!.year,
                                        to!.month,
                                        to!.day,
                                        23,
                                        59,
                                        59,
                                      ),
                              ),
                            );
                            AppResources.back();
                          },
                          child: const Text('Apply'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        isScrollControlled: true,
      );
    } finally {
      routeController.dispose();
    }
  }

  void _confirmClearHistory(
    BuildContext context,
    HistoryFeatureState controller,
  ) {
    AppResources.defaultDialog(
      title: 'Clear History',
      middleText: 'Are you sure you want to delete all history logs?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: AppTheme.errorColor,
      onConfirm: () {
        controller.clearHistory();
        AppResources.back();
      },
    );
  }
}
