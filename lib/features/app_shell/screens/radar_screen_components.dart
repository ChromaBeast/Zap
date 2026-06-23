part of 'radar_screen.dart';

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _RadarSection extends StatelessWidget {
  const _RadarSection({
    required this.title,
    required this.targets,
    required this.onTap,
  });

  final String title;
  final List<_RadarTarget> targets;
  final Future<void> Function(_RadarTarget target) onTap;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.8),
                  ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 14,
              children: targets
                  .map(
                    (target) => _RadarTargetCard(
                      target: target,
                      onTap: () => onTap(target),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }
}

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

class _RadarTargetCard extends StatelessWidget {
  const _RadarTargetCard({
    required this.target,
    required this.onTap,
  });

  final _RadarTarget target;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 156,
      child: Material(
        color: theme.cardColor.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            unawaited(onTap());
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: _RadarAvatar(target: target),
                ),
                const SizedBox(height: 14),
                Text(
                  target.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  target.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.64),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _radarAccent(target.kind).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    target.peer.publicKey == 'nearby-native'
                        ? 'Native Nearby'
                        : 'Nearby',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _radarAccent(target.kind),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
