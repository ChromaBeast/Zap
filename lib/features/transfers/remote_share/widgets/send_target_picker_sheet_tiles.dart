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
        onLongPress: () {
          if (!Zap.isRegistered<SendSchedulePresetService>()) return;
          final auth = Zap.find<AuthService>();
          final uid = auth.currentUser?.uid;
          if (uid == null || uid.isEmpty) return;
          Zap.find<SendSchedulePresetService>().addPreset(
            label: device.name,
            targetUserId: uid,
            targetDeviceId: device.id,
          );
          AppToast.success('Preset saved for ${device.name}');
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

class _TargetAvatarButton extends StatefulWidget {
  const _TargetAvatarButton({
    required this.avatar,
    required this.label,
    required this.onTap,
    this.onLongPress,
  });

  final Widget avatar;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  State<_TargetAvatarButton> createState() => _TargetAvatarButtonState();
}

class _TargetAvatarButtonState extends State<_TargetAvatarButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = _pressed || _hovered;
    final accent = Zap.theme.colorScheme.primary;
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: 'Send to ${widget.label}',
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              child: AnimatedSlide(
                offset: Offset(0, active ? -0.05 : 0),
                duration: ZapMotion.hoverDuration,
                curve: ZapMotion.ease,
                child: AnimatedScale(
                  scale: _pressed ? 0.97 : (active ? 1.04 : 1),
                  duration: ZapMotion.hoverDuration,
                  curve: ZapMotion.spring,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: active
                          ? ZapTokens.glow(accent, _pressed ? 18 : 28)
                          : const [],
                    ),
                    child: InkResponse(
                      onTap: widget.onTap,
                      onLongPress: widget.onLongPress,
                      radius: 38,
                      containedInkWell: true,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 68,
                        height: 68,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (active)
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.32),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            Center(child: widget.avatar),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Zap.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _EmptyTargetState extends StatelessWidget {
  const _EmptyTargetState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No devices, friends, or nearby receivers are ready yet. Try Scan QR or add files first.',
        textAlign: TextAlign.center,
        style: Zap.textTheme.bodyMedium?.copyWith(
          color: Zap.theme.colorScheme.onSurface.withValues(alpha: 0.62),
        ),
      ),
    );
  }
}
