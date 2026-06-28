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
    return ZapChip(
      label: label,
      isSelected: selected,
      onTap: onTap,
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
        padding: const EdgeInsets.only(bottom: ZapTokens.space24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: ZapTokens.titleLg.copyWith(
                fontWeight: FontWeight.w800,
                color: ZapTokens.textFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space12),
            Wrap(
              spacing: ZapTokens.space12,
              runSpacing: ZapTokens.space12,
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


class _RadarTargetCard extends StatelessWidget {
  const _RadarTargetCard({
    required this.target,
    required this.onTap,
  });

  final _RadarTarget target;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = _radarAccent(target.kind);
    return SizedBox(
      width: 156,
      child: ZapCard(
        borderRadius: ZapTokens.r24,
        glow: accentColor,
        onTap: () {
          unawaited(onTap());
        },
        padding: const EdgeInsets.all(ZapTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _RadarAvatar(target: target),
            ),
            const SizedBox(height: ZapTokens.space12),
            Text(
              target.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: ZapTokens.titleMd.copyWith(
                fontWeight: FontWeight.w800,
                color: ZapTokens.textFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space4),
            Text(
              target.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ZapTokens.bodyMd.copyWith(
                color: ZapTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space12),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(ZapTokens.rFull),
              ),
              child: Text(
                target.peer.publicKey == 'nearby-native'
                    ? 'Native Nearby'
                    : 'Nearby',
                style: ZapTokens.label.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
