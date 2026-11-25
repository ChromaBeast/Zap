part of 'history_feature_state.dart';

extension HistoryFeatureStateFilter on HistoryFeatureState {
  List<TransferHistoryTableData> _computeFilteredHistory(
      List<TransferHistoryTableData> source,
      String q,
      HistoryFilterState filters) {
    return source.where((entry) {
      if (q.isNotEmpty &&
          !entry.fileName.toLowerCase().contains(q) &&
          !entry.userOrDeviceName.toLowerCase().contains(q)) {
        return false;
      }
      if (filters.direction == HistoryDirectionFilter.sent && !entry.isSender) {
        return false;
      }
      if (filters.direction == HistoryDirectionFilter.received &&
          entry.isSender) {
        return false;
      }
      if (!historyStatusFilterMatches(entry.status, filters.status)) {
        return false;
      }
      if (filters.from != null && entry.timestamp.isBefore(filters.from!)) {
        return false;
      }
      if (filters.to != null && entry.timestamp.isAfter(filters.to!)) {
        return false;
      }
      if (filters.route.trim().isNotEmpty) {
        final metadata = metadataFor(entry);
        final routeLabel = metadata?.routeLabel.toLowerCase() ?? '';
        if (!routeLabel.contains(filters.route.trim().toLowerCase())) {
          return false;
        }
      }
      if (!historyCategoryMatches(entry.fileName, filters.category)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }
}

const _pendingHistoryStatuses = {
  'pending',
  'inprogress',
  'in_progress',
  'transferring',
  'queued',
};

/// Status filter over the stored row status. Success includes skipped;
/// failed covers every non-success terminal outcome; pending matches the
/// known in-flight spellings only.
bool historyStatusFilterMatches(String status, HistoryStatusFilter filter) {
  final outcome = parseTransferOutcome(status);
  return switch (filter) {
    HistoryStatusFilter.all => true,
    HistoryStatusFilter.success => outcome?.isSuccess ?? false,
    HistoryStatusFilter.failed => outcome?.isFailure ?? false,
    HistoryStatusFilter.pending =>
      _pendingHistoryStatuses.contains(status.trim().toLowerCase()),
  };
}
