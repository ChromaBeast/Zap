enum HistoryDirectionFilter {
  all,
  sent,
  received,
}

enum HistoryStatusFilter {
  all,
  success,
  failed,
  pending,
}

enum HistoryCategory {
  all,
  images,
  videos,
  audio,
  documents,
  archives,
}

class HistoryFilterState {
  const HistoryFilterState({
    this.direction = HistoryDirectionFilter.all,
    this.status = HistoryStatusFilter.all,
    this.category = HistoryCategory.all,
    this.route = '',
    this.from,
    this.to,
  });

  final HistoryDirectionFilter direction;
  final HistoryStatusFilter status;
  final HistoryCategory category;
  final String route;
  final DateTime? from;
  final DateTime? to;

  /// True when any filter narrows the list (search is tracked separately).
  bool get isActive =>
      direction != HistoryDirectionFilter.all ||
      status != HistoryStatusFilter.all ||
      category != HistoryCategory.all ||
      route.trim().isNotEmpty ||
      from != null ||
      to != null;

  HistoryFilterState copyWith({
    HistoryDirectionFilter? direction,
    HistoryStatusFilter? status,
    HistoryCategory? category,
    String? route,
    DateTime? from,
    DateTime? to,
    bool clearDates = false,
  }) {
    return HistoryFilterState(
      direction: direction ?? this.direction,
      status: status ?? this.status,
      category: category ?? this.category,
      route: route ?? this.route,
      from: clearDates ? null : (from ?? this.from),
      to: clearDates ? null : (to ?? this.to),
    );
  }
}

class HistoryBulkSelectionState {
  const HistoryBulkSelectionState({
    this.enabled = false,
    this.ids = const <String>{},
  });

  final bool enabled;
  final Set<String> ids;

  HistoryBulkSelectionState copyWith({
    bool? enabled,
    Set<String>? ids,
  }) {
    return HistoryBulkSelectionState(
      enabled: enabled ?? this.enabled,
      ids: ids ?? this.ids,
    );
  }
}
