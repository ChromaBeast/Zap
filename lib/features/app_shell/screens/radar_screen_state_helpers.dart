part of 'radar_screen.dart';

extension _RadarScreenStateHelpers on _RadarScreenState {
  void _refreshRadar(LocalNearbyService discovery) {
    discovery.startWatchingNearby();
    // ignore: invalid_use_of_protected_member
    setState(() {
      _filterState = _filterState.copyWith(refreshedAt: DateTime.now());
    });
  }
}

Widget _buildQuietRadarState() {
  return const Padding(
    padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
    child: EmptyStateWidget(
      title: 'Radar is quiet',
      message: 'Nearby people and devices will appear here when '
          'local discovery finds them.',
      icon: Icons.radar_rounded,
    ),
  );
}
