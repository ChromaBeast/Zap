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
              ringCount: 5,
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

Future<void> _showQuickTransferSheet(
  BuildContext context, {
  required _RadarTarget target,
  required RemoteShareWorkflow remoteShare,
}) {
  return Zap.bottomSheet(
    SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ZapTokens.space20,
          ZapTokens.space12,
          ZapTokens.space20,
          ZapTokens.space24,
        ),
        child: AppSignalBuilder(() {
          final selectedCount = remoteShare.selectedFiles.length;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(ZapTokens.rFull),
                  ),
                ),
              ),
              const SizedBox(height: ZapTokens.space20),
              Row(
                children: [
                  _RadarAvatar(target: target),
                  const SizedBox(width: ZapTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          target.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ZapTokens.displayMd.copyWith(
                            color: ZapTokens.textFor(context),
                          ),
                        ),
                        const SizedBox(height: ZapTokens.space4),
                        Text(
                          '${target.subtitle} - ${target.peer.publicKey == 'nearby-native' ? 'Native Nearby' : 'Nearby'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ZapTokens.bodyMd.copyWith(
                            color: ZapTokens.mutedTextFor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ZapTokens.space20),
              Wrap(
                spacing: ZapTokens.space8,
                runSpacing: ZapTokens.space8,
                children: [
                  _MetricPill(label: '$selectedCount', value: 'selected'),
                  const _MetricPill(label: 'Route', value: 'nearby'),
                  const _MetricPill(label: 'Verify', value: 'checksum'),
                ],
              ),
              const SizedBox(height: ZapTokens.space20),
              ZapButton(
                label: selectedCount == 0 ? 'Pick Files & Send' : 'Send Now',
                fullWidth: true,
                icon: Icons.send_rounded,
                onTap: () async {
                  Zap.back();
                  if (target.device != null) {
                    await remoteShare.pickAndSendToDevice(target.device!);
                    return;
                  }
                  await remoteShare.sendSelectedFilesToNearbyPeer(target.peer);
                },
              ),
              const SizedBox(height: ZapTokens.space8),
              ZapButton(
                label: 'Cancel',
                variant: ZapButtonVariant.ghost,
                fullWidth: true,
                onTap: Zap.back,
              ),
            ],
          );
        }),
      ),
    ),
    isScrollControlled: true,
  );
}

class _RadarAvatar extends StatelessWidget {
  const _RadarAvatar({required this.target});

  final _RadarTarget target;

  @override
  Widget build(BuildContext context) {
    final accent = _radarAccent(target.kind);
    return CircleAvatar(
      radius: 28,
      backgroundColor: accent.withValues(alpha: 0.14),
      child: target.kind == _RadarTargetKind.friend
          ? Text(
              target.label.characters.first.toUpperCase(),
              style: TextStyle(
                color: accent,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            )
          : Icon(
              target.kind == _RadarTargetKind.device
                  ? _deviceIcon(target.device?.os ?? '')
                  : Icons.wifi_tethering_rounded,
              size: 28,
              color: accent,
            ),
    );
  }
}

enum _RadarTargetKind {
  device,
  friend,
  guest,
}

class _RadarTarget {
  const _RadarTarget._({
    required this.kind,
    required this.label,
    required this.subtitle,
    required this.peer,
    this.device,
    this.friend,
  });

  factory _RadarTarget.device({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
    required DeviceModel device,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.device,
      label: label,
      subtitle: subtitle,
      peer: peer,
      device: device,
    );
  }

  factory _RadarTarget.friend({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
    required Friend friend,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.friend,
      label: label,
      subtitle: subtitle,
      peer: peer,
      friend: friend,
    );
  }

  factory _RadarTarget.guest({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.guest,
      label: label,
      subtitle: subtitle,
      peer: peer,
    );
  }

  final _RadarTargetKind kind;
  final String label;
  final String subtitle;
  final LocalNearbyPeer peer;
  final DeviceModel? device;
  final Friend? friend;
}

Color _radarAccent(_RadarTargetKind kind) {
  switch (kind) {
    case _RadarTargetKind.device:
      return const Color(0xFF135BEC);
    case _RadarTargetKind.friend:
      return const Color(0xFF2EAD62);
    case _RadarTargetKind.guest:
      return const Color(0xFF00A99D);
  }
}

IconData _deviceIcon(String os) {
  switch (os.toLowerCase()) {
    case 'android':
      return Icons.phone_android_rounded;
    case 'ios':
      return Icons.phone_iphone_rounded;
    case 'windows':
      return Icons.laptop_windows_rounded;
    case 'macos':
      return Icons.laptop_mac_rounded;
    case 'web':
      return Icons.language_rounded;
    default:
      return Icons.devices_other_rounded;
  }
}

String _friendLabel(Friend friend) {
  if (friend.friendDisplayName.trim().isNotEmpty) {
    return friend.friendDisplayName.trim();
  }
  final email = friend.friendEmail.trim();
  if (email.contains('@')) {
    return email.split('@').first;
  }
  return email.isNotEmpty ? email : 'Friend';
}
