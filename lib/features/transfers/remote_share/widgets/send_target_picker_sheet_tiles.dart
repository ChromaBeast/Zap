part of 'send_target_picker_sheet.dart';

SliverGridDelegateWithFixedCrossAxisCount _targetGridDelegateForWidth(
  double width,
) {
  if (width < 360) {
    return const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 14,
      crossAxisSpacing: 12,
      mainAxisExtent: 132,
    );
  }

  if (width < 520) {
    return const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      mainAxisSpacing: 16,
      crossAxisSpacing: 12,
      mainAxisExtent: 124,
    );
  }

  return const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 4,
    mainAxisSpacing: 18,
    crossAxisSpacing: 12,
    mainAxisExtent: 112,
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
          color: Zap.theme.dividerColor,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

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
            fontWeight: FontWeight.w800,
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
        fontWeight: FontWeight.w800,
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
              sliver: SliverGrid(
                gridDelegate:
                    _targetGridDelegateForWidth(constraints.crossAxisExtent),
                delegate: SliverChildBuilderDelegate(
                  itemBuilder,
                  childCount: childCount,
                ),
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
        const SliverToBoxAdapter(child: _SectionHeader(title: 'Remote')),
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
        onTap: () async {
          Zap.back();
          await controller.sendFilesToDeviceAndRemember(device);
        },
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
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${device.os} - ${device.isRecentlyActive ? 'Ready' : 'Last seen'}',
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
