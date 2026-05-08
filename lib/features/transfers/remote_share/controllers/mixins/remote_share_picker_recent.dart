part of '../remote_share_workflow.dart';

mixin _RemoteSharePickerRecentMixin on _RemoteShareStateMixin {
  Future<List<_RecentSendCandidate>> _loadRecentSendCandidates({
    int limit = 8,
  }) async {
    final historyService = AppResources.find<HistoryService>();
    final metadataService = AppResources.find<TransferHistoryMetadataService>();
    final history = await historyService.getHistory(limit: 60);
    final seenPaths = <String>{};
    final results = <_RecentSendCandidate>[];

    for (final entry in history) {
      if (!entry.isSender) continue;
      final path = entry.filePath;
      if (path == null || path.isEmpty) continue;
      final normalizedPath = path.toLowerCase();
      if (!seenPaths.add(normalizedPath)) continue;
      if (!kIsWeb && !File(path).existsSync()) continue;

      final metadata = metadataService.metadataForHistory(entry.id);
      results.add(
        _RecentSendCandidate(
          name: entry.fileName,
          path: path,
          size: entry.fileSize,
          sentAt: entry.timestamp,
          targetLabel: metadata?.receiverLabel ?? entry.userOrDeviceName,
        ),
      );
      if (results.length >= limit) {
        break;
      }
    }

    return results;
  }

  Future<_RecentSendSelection?> _showRecentSendSheet(
    List<_RecentSendCandidate> recentFiles,
  ) {
    return AppResources.bottomSheet<_RecentSendSelection>(
      SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: AppResources.theme.bottomSheetTheme.backgroundColor ??
                AppResources.theme.cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppResources.theme.dividerColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Recent files',
                style: AppResources.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Reuse something you already sent, or choose a different file.',
                style: AppResources.textTheme.bodyMedium?.copyWith(
                  color:
                      AppResources.theme.colorScheme.onSurface.withValues(alpha: 0.68),
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: AppResources.height * 0.42),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: recentFiles.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final candidate = recentFiles[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: AppResources.theme.dividerColor.withValues(alpha: 0.72),
                        ),
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0x1A135BEC),
                        child: Icon(
                          Icons.history_rounded,
                          color: Color(0xFF135BEC),
                        ),
                      ),
                      title: Text(
                        candidate.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppResources.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        'Sent to ${candidate.targetLabel} ${_formatRecentSendTime(candidate.sentAt)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        _formatRecentSendSize(candidate.size),
                        style: AppResources.textTheme.labelMedium?.copyWith(
                          color: AppResources.theme.colorScheme.onSurface
                              .withValues(alpha: 0.62),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onTap: () {
                        AppResources.back(
                          result: _RecentSendSelection.files(
                            [
                              PlatformFile(
                                name: candidate.name,
                                path: candidate.path,
                                size: candidate.size,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton(
                    onPressed: () => AppResources.back(),
                    child: const Text('Cancel'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () {
                      AppResources.back(result: const _RecentSendSelection.browse());
                    },
                    icon: const Icon(Icons.folder_open_rounded),
                    label: const Text('Choose different files'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  String _formatRecentSendTime(DateTime sentAt) {
    final diff = DateTime.now().difference(sentAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${sentAt.day}/${sentAt.month}/${sentAt.year}';
  }

  String _formatRecentSendSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
  }
}
