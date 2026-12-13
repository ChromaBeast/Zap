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
          style: AppTokens.titleLg.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space2),
        Text(
          subtitle,
          style: AppTokens.bodyMd.copyWith(
            fontSize: 13,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}

/// Uppercase overline section label (NEARBY / FRIENDS / MY DEVICES).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: AppTokens.label.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: AppTokens.trackingCaps,
        color: AppTokens.mutedTextFor(context),
      ),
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
            const SliverToBoxAdapter(child: SizedBox(height: AppTokens.space8)),
            SliverPadding(
              padding: const EdgeInsets.only(bottom: AppTokens.space16),
              sliver: SliverList.separated(
                itemCount: childCount,
                itemBuilder: itemBuilder,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppTokens.space8),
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
    this.fold,
  });

  final List<DeviceModel> devices;
  final RemoteShareWorkflow controller;

  /// "Show offline devices" line under the list, when some are folded.
  final Widget? fold;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
            child: _SectionHeader(title: AppCopy.text('ui17b9f9c'))),
        const SliverToBoxAdapter(child: SizedBox(height: AppTokens.space8)),
        SliverList.separated(
          itemCount: devices.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space8),
          itemBuilder: (context, index) {
            final device = devices[index];
            return _RemoteDeviceRow(
              device: device,
              controller: controller,
            );
          },
        ),
        if (fold != null) ...[
          const SliverToBoxAdapter(child: SizedBox(height: AppTokens.space4)),
          SliverToBoxAdapter(child: fold),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppTokens.space8)),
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
    return CircularTargetCard(
      target: DevicePickerTargets.device(
        device,
        mode: controller.sendMode.value,
        sameLocalNetwork: device.isRecentlyActive &&
            controller.sendMode.value != TransferSendMode.remote &&
            controller.deviceService.isLikelySameLocalNetwork(device),
        onTap: () => _sendToPickedTarget(
          controller,
          () => controller.sendFilesToDeviceAndRemember(device),
        ),
        onRemoveTap: () => confirmSavedDeviceRemoval(
          context,
          device: device,
          remove: () => controller.deviceService.removeDeviceById(device.id),
        ),
      ),
    );
  }
}
