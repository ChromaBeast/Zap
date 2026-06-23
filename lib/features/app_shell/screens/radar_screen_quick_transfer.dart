part of 'radar_screen.dart';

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
