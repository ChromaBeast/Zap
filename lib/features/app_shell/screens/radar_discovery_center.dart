part of 'radar_screen.dart';

class _RadarDiscoveryCenter extends StatelessWidget {
  const _RadarDiscoveryCenter({
    required this.targets,
    required this.scanning,
  });

  final List<_RadarTarget> targets;
  final bool scanning;

  @override
  Widget build(BuildContext context) {
    final markerPositions = [
      const Offset(-0.46, -0.2),
      const Offset(0.36, -0.38),
      const Offset(0.56, 0.18),
      const Offset(-0.18, 0.52),
      const Offset(-0.62, 0.22),
    ];
    final markers = <ZapRadarMarker>[
      for (var i = 0; i < targets.length.clamp(0, markerPositions.length); i++)
        ZapRadarMarker(
          position: markerPositions[i],
          label: targets[i].label,
          color: _radarAccent(targets[i].kind),
        ),
    ];

    return ZapCard(
      padding: const EdgeInsets.all(ZapTokens.space16),
      glow: scanning ? ZapTokens.signalBlue : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Discovery Center',
                  style: ZapTokens.displayMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
              ),
              ZapStatusChip(
                status: scanning ? ZapStatus.success : ZapStatus.pending,
                label: scanning ? 'Scanning' : 'Paused',
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space12),
          Center(
            child: ZapRadarPulse(
              active: scanning,
              size: 260,
              ringCount: 2,
              showSweep: false,
              showParticles: false,
              deviceMarkers: markers,
            ),
          ),
          const SizedBox(height: ZapTokens.space12),
          Wrap(
            spacing: ZapTokens.space8,
            runSpacing: ZapTokens.space8,
            children: [
              _MetricPill(label: '${targets.length}', value: 'found'),
              const _MetricPill(label: 'LAN Direct', value: 'route'),
              const _MetricPill(label: 'Verified', value: 'ready'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space12,
        vertical: ZapTokens.space8,
      ),
      decoration: BoxDecoration(
        color: ZapTokens.signalBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(ZapTokens.rFull),
      ),
      child: Text(
        '$label $value',
        style: ZapTokens.label.copyWith(
          color: ZapTokens.textFor(context),
        ),
      ),
    );
  }
}
