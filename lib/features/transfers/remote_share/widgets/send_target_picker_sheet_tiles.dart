part of 'send_target_picker_sheet.dart';

class _SheetTitleBlock extends StatelessWidget {
  const _SheetTitleBlock({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Zap.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: Zap.textTheme.bodyMedium?.copyWith(
            color: Zap.theme.colorScheme.onSurface.withValues(alpha: 0.68),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Zap.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: Zap.theme.colorScheme.onSurface.withValues(alpha: 0.78),
      ),
    );
  }
}

class _HeaderActionChip extends StatelessWidget {
  const _HeaderActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
      side: BorderSide(color: Zap.theme.dividerColor),
      backgroundColor: Zap.theme.cardColor,
      labelStyle: Zap.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    );
  }
}

class _TargetGridSection extends StatelessWidget {
  const _TargetGridSection({
    required this.title,
    required this.childCount,
    required this.itemBuilder,
  });

  final String title;
  final int childCount;
  final Widget Function(BuildContext context, int index) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(child: _SectionHeader(title: title)),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 22),
              sliver: SliverList.separated(
                itemCount: childCount,
                itemBuilder: itemBuilder,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RemoteDeviceListSection extends StatelessWidget {
  const _RemoteDeviceListSection({
    required this.devices,
    required this.controller,
  });

  final List<DeviceModel> devices;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        const SliverToBoxAdapter(child: _SectionHeader(title: 'My devices')),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverList.separated(
          itemCount: devices.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final device = devices[index];
            return _RemoteDeviceRow(
              device: device,
              controller: controller,
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 22)),
      ],
    );
  }
}

class _RemoteDeviceRow extends StatelessWidget {
  const _RemoteDeviceRow({
    required this.device,
    required this.controller,
  });

  final DeviceModel device;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.cardColor.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _sendToPickedTarget(
          controller,
          () => controller.sendFilesToDeviceAndRemember(device),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              _DeviceAvatar(device: device),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Zap.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${device.os} · ${!device.isRecentlyActive ? 'Offline · Open Zap' : controller.sendMode.value != TransferSendMode.remote && controller.deviceService.isLikelySameLocalNetwork(device) ? 'Same Wi-Fi · Check connection' : controller.sendMode.value == TransferSendMode.local ? 'Local connection needs discovery' : 'Internet · Available'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Zap.textTheme.bodySmall?.copyWith(
                        color: Zap.theme.colorScheme.onSurface
                            .withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
