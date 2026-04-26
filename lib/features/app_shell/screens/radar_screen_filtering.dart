part of 'radar_screen.dart';

extension _RadarScreenFiltering on _RadarScreenState {
  List<_RadarTarget> _applyFilters(List<_RadarTarget> targets) {
    final query = _filterState.query.trim().toLowerCase();
    final filtered = targets.where((target) {
      if (_filterState.onlyOnline && target.peer.isExpired) {
        return false;
      }
      if (query.isEmpty) return true;
      final searchable = '${target.label} ${target.subtitle}'.toLowerCase();
      return searchable.contains(query);
    }).toList(growable: false);

    if (_filterState.sortMode == RadarSortMode.name) {
      filtered.sort(
          (a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    }
    return filtered;
  }
}
