part of 'device_picker_section.dart';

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final gridWidth = constraints.maxWidth;
        final crossAxisCount = appTargetGridColumns(gridWidth);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _GridSectionTitle(title: title),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 18,
                crossAxisSpacing: 12,
                mainAxisExtent: 112,
              ),
              itemCount: childCount,
              itemBuilder: itemBuilder,
            ),
            const SizedBox(height: 22),
          ],
        );
      },
    );
  }
}

class _GridSectionTitle extends StatelessWidget {
  const _GridSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppResources.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppResources.theme.colorScheme.onSurface.withValues(alpha: 0.78),
      ),
    );
  }
}

class _TargetAvatarButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Send to $label',
          child: InkResponse(
            onTap: onTap,
            onLongPress: onLongPress,
            radius: 36,
            containedInkWell: true,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 64,
              height: 64,
              child: Center(child: avatar),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppResources.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _DeviceGridItem extends StatelessWidget {
  const _DeviceGridItem({
    required this.device,
    required this.onTap,
    this.onLongPress,
  });

  final DeviceModel device;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: _DeviceAvatar(device: device),
      label: device.name,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class _FriendGridItem extends StatelessWidget {
  const _FriendGridItem({
    required this.friend,
    required this.onTap,
  });

  final Friend friend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: _FriendAvatar(friend: friend),
      label: _friendLabel(friend),
      onTap: onTap,
    );
  }
}

class _NearbyGridItem extends StatelessWidget {
  const _NearbyGridItem({
    required this.peer,
    required this.onTap,
  });

  final OfflineNearbyPeer peer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: const _NearbyAvatar(),
      label: peer.displayName,
      onTap: onTap,
    );
  }
}

class _EmptyTargetState extends StatelessWidget {
  const _EmptyTargetState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: AppResources.textTheme.bodyMedium?.copyWith(
          color:
              AppResources.theme.colorScheme.onSurface.withValues(alpha: 0.62),
        ),
      ),
    );
  }
}
