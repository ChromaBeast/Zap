import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/models/global_search_result.dart';
import 'package:zap/features/app_shell/services/global_search_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _queryController = TextEditingController();
  final _results = <GlobalSearchResult>[].signal;
  Timer? _debounce;
  bool _loading = false;

  GlobalSearchService get _search => AppResources.find<GlobalSearchService>();

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () async {
      final query = value.trim();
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
    final controller = AppResources.find<MainShellState>();
    switch (result.type) {
      case GlobalSearchResultType.device:
        controller.showHome();
        await AppResources.offAllNamed(AppRoutes.navigation);
        return;
      case GlobalSearchResultType.friend:
        controller.showFriends();
        await AppResources.offAllNamed(AppRoutes.navigation);
        return;
      case GlobalSearchResultType.history:
        controller.showHistory();
        final payload = result.payload;
        if (payload is TransferHistoryTableData) {
          await AppResources.offAllNamed(
            AppRoutes.navigation,
            arguments: {'historySearch': payload.fileName},
          );
          return;
        }
        await AppResources.offAllNamed(AppRoutes.navigation);
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const CustomAppBar(
                title: 'Search',
                implyLeading: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                child: TextField(
                  controller: _queryController,
                  onChanged: _onQueryChanged,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search devices, friends, and history',
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AppSignalBuilder(() {
                  if (_loading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (_results.isEmpty) {
                    return Center(
                      child: Text(
                        'Start typing to search across your app.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.64),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemBuilder: (context, index) {
                      final result = _results[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        tileColor: theme.cardColor.withValues(alpha: 0.9),
                        leading: Icon(_iconFor(result.type)),
                        title: Text(result.title),
                        subtitle: Text(result.subtitle),
                        onTap: () => _openResult(result),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemCount: _results.length,
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(GlobalSearchResultType type) {
    switch (type) {
      case GlobalSearchResultType.device:
        return Icons.devices_rounded;
      case GlobalSearchResultType.friend:
        return Icons.people_alt_rounded;
      case GlobalSearchResultType.history:
        return Icons.history_rounded;
    }
  }
}
