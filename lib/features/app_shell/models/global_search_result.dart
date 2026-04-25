enum GlobalSearchResultType {
  device,
  friend,
  history,
}

class GlobalSearchResult {
  const GlobalSearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.payload,
    this.score = 0,
  });

  final String id;
  final GlobalSearchResultType type;
  final String title;
  final String subtitle;
  final Object? payload;
  final int score;
}
