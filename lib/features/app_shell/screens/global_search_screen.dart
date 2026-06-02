import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/models/global_search_result.dart';
import 'package:zap/features/app_shell/services/global_search_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_search_bar.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _results = <GlobalSearchResult>[].signal;
  String _query = '';
  Timer? _debounce;
  bool _loading = false;

  GlobalSearchService get _search => Zap.find<GlobalSearchService>();

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () async {
      final query = value.trim();
      setState(() {
        _query = query;
      });
      if (query.isEmpty) {
        _results.clear();
        return;
      }
      setState(() => _loading = true);
      final next = await _search.search(query);
      _results.assignAll(next);
      if (mounted) setState(() => _loading = false);
    });
  }

  Future<void> _openResult(GlobalSearchResult result) async {
    final controller = Zap.find<MainShellState>();
    switch (result.type) {
      case GlobalSearchResultType.device:
        controller.showHome();
        await Zap.offAllNamed(AppRoutes.navigation);
        return;
      case GlobalSearchResultType.friend:
        controller.showFriends();
        await Zap.offAllNamed(AppRoutes.navigation);
        return;
      case GlobalSearchResultType.history:
        controller.showHistory();
        final payload = result.payload;
        if (payload is TransferHistoryTableData) {
          await Zap.offAllNamed(
            AppRoutes.navigation,
            arguments: {'historySearch': payload.fileName},
          );
          return;
        }
        await Zap.offAllNamed(AppRoutes.navigation);
        return;
    }
  }

  Widget _buildRichTitle(String text, String query, BuildContext context) {
    if (query.isEmpty) return Text(text);
    final index = text.toLowerCase().indexOf(query.toLowerCase());
    if (index == -1) return Text(text);

    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const ZapAppBar(titleText: 'Search'),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ZapSearchBar(
                hint: 'Search devices, friends, and history...',
                onChanged: _onQueryChanged,
                autoFocus: true,
              ),
            ),
            Expanded(
              child: AppSignalBuilder(() {
                if (_loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (_results.isEmpty) {
                  return ZapEmptyState(
                    iconData: LucideIcons.search,
                    headline: _query.isEmpty ? 'Start Typing to Search' : 'No Results Found',
                    subtext: _query.isEmpty
                        ? 'Search for nearby devices, contacts, or past file transfers.'
                        : 'We couldn\'t find any match for "$_query".',
                  );
                }

                // Group by type
                final Map<GlobalSearchResultType, List<GlobalSearchResult>> grouped = {};
                for (final res in _results) {
                  grouped.putIfAbsent(res.type, () => []).add(res);
                }

                final sortedTypes = grouped.keys.toList();

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  itemCount: sortedTypes.length,
                  itemBuilder: (context, sectionIndex) {
                    final type = sortedTypes[sectionIndex];
                    final sectionResults = grouped[type]!;
                    String sectionTitle;
                    IconData fallbackIcon;
                    switch (type) {
                      case GlobalSearchResultType.device:
                        sectionTitle = 'Devices';
                        fallbackIcon = LucideIcons.smartphone;
                        break;
                      case GlobalSearchResultType.friend:
                        sectionTitle = 'People';
                        fallbackIcon = LucideIcons.user;
                        break;
                      case GlobalSearchResultType.history:
                        sectionTitle = 'History';
                        fallbackIcon = LucideIcons.history;
                        break;
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ZapSectionHeader(title: sectionTitle),
                        ...sectionResults.map((result) {
                          return ZapListTile(
                            leading: ZapAvatar(size: 40, fallbackIcon: fallbackIcon),
                            titleWidget: _buildRichTitle(result.title, _query, context),
                            subtitle: result.subtitle,
                            onTap: () => _openResult(result),
                          );
                        }),
                      ],
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
