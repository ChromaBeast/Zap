import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';

class HistoryHeader extends ConsumerStatefulWidget {
  const HistoryHeader({super.key});

  @override
  ConsumerState<HistoryHeader> createState() => _HistoryHeaderState();
}

class _HistoryHeaderState extends ConsumerState<HistoryHeader> {
  bool _searching = false;
  final TextEditingController _searchText = TextEditingController();
  AppSubscription? _querySub;

  @override
  void initState() {
    super.initState();
    // Keep the field in step with query changes made elsewhere (the
    // filtered-zero "Clear filters" action, the search route handoff).
    _querySub = listenSignal<String>(
      ref.read(historyStateProvider).searchQuery,
      _syncSearchField,
    );
  }

  void _syncSearchField(String query) {
    if (!mounted) return;
    if (_searchText.text != query) _searchText.text = query;
    if (query.isNotEmpty && !_searching) setState(() => _searching = true);
  }

  @override
  void dispose() {
    _querySub?.dispose();
    _searchText.dispose();
    super.dispose();
  }

  void _toggleSearch(HistoryFeatureState controller) {
    setState(() => _searching = !_searching);
    if (!_searching) controller.searchQuery.value = '';
  }

  void _confirmClear(HistoryFeatureState controller) {
    Zap.dialog(
      AppConfirmDialog(
        icon: LucideIcons.trash,
        titleText: AppCopy.text('ui10a76e23'),
        contentText: AppCopy.text('ui6cd71667'),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(),
        primaryLabel: AppCopy.text('ui4a57fc2'),
        primaryDestructive: true,
        onPrimary: () {
          Zap.back();
          controller.clearHistory();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(historyStateProvider);

    return AppSignalBuilder(() {
      final bulk = controller.bulkState.value;
      if (bulk.enabled) {
        return _SelectHeader(
          count: bulk.ids.length,
          onClose: () => controller.toggleBulkSelectionMode(false),
        );
      }
      final analytics = controller.analytics;
      final totalFiles = analytics.total;
      final totalVolume = FileSizeFormatter.format(analytics.totalBytes);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPageHeader(
            title: AppCopy.text('ui7d96597f'),
            subtitleStyle: AppTokens.bodyMd.copyWith(
              fontSize: 13,
              color: AppTokens.mutedTextFor(context),
            ),
            subtitle: AppCopy.text('uic25fc0d8', [
              (totalFiles).toString(),
              (analytics.sentCount).toString(),
              (totalVolume).toString()
            ]),
            actions: [
              AppPageHeaderButton(
                icon: _searching ? LucideIcons.x : LucideIcons.search,
                onPressed: () => _toggleSearch(controller),
              ),
              _MoreMenu(
                onSelect: () => controller.toggleBulkSelectionMode(true),
                onClear: () => _confirmClear(controller),
              ),
            ],
          ),
          if (_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: true,
                controller: _searchText,
                onChanged: (value) => controller.searchQuery.value = value,
                decoration: InputDecoration(
                  hintText: AppCopy.translate('Search history'),
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                ),
              ),
            ),
        ],
      );
    });
  }
}

/// The ⋯ menu: bulk select and clear. Clearing used to be a one-tap button;
/// it now sits behind the menu and a confirm dialog.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.onSelect, required this.onClear});

  final VoidCallback onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: AppCopy.text('ui3074e04b'),
      onSelected: (action) => action(),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r16)),
      child: const IgnorePointer(
          child: AppPageHeaderButton(icon: LucideIcons.ellipsis)),
      itemBuilder: (context) => [
        PopupMenuItem(value: onSelect, child: Text(AppCopy.text('uib26d54ce'))),
        PopupMenuItem(
          value: onClear,
          child: Text(AppCopy.text('ui3813826e'),
              style: TextStyle(color: AppTokens.dangerFor(context))),
        ),
      ],
    );
  }
}

/// Select mode: tonal close + "N selected" (Display M).
class _SelectHeader extends StatelessWidget {
  const _SelectHeader({required this.count, required this.onClose});

  final int count;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          AppIconButton(
            icon: LucideIcons.x,
            iconSize: 20,
            color: AppTokens.textFor(context),
            onTap: onClose,
            tooltip: AppCopy.text('ui35afca3b'),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Text(
              AppCopy.text('ui3826ddde', [count.toString()]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTokens.displayMd.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
