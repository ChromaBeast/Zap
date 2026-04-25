enum RadarFilterSegment {
  all,
  myDevices,
  people,
  guests,
}

enum RadarSortMode {
  relevance,
  name,
}

class RadarFilterState {
  const RadarFilterState({
    this.segment = RadarFilterSegment.all,
    this.onlyOnline = false,
    this.sortMode = RadarSortMode.relevance,
    this.query = '',
    required this.refreshedAt,
  });

  final RadarFilterSegment segment;
  final bool onlyOnline;
  final RadarSortMode sortMode;
  final String query;
  final DateTime refreshedAt;

  factory RadarFilterState.initial() => RadarFilterState(
        refreshedAt: DateTime.now(),
      );

  RadarFilterState copyWith({
    RadarFilterSegment? segment,
    bool? onlyOnline,
    RadarSortMode? sortMode,
    String? query,
    DateTime? refreshedAt,
  }) {
    return RadarFilterState(
      segment: segment ?? this.segment,
      onlyOnline: onlyOnline ?? this.onlyOnline,
      sortMode: sortMode ?? this.sortMode,
      query: query ?? this.query,
      refreshedAt: refreshedAt ?? this.refreshedAt,
    );
  }
}
