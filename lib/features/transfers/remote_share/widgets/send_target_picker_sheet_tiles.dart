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
          color: AppResources.theme.dividerColor,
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
          style: AppResources.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: AppResources.textTheme.bodyMedium?.copyWith(
            color: AppResources.theme.colorScheme.onSurface.withValues(alpha: 0.68),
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
      style: AppResources.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: AppResources.theme.colorScheme.onSurface.withValues(alpha: 0.78),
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
      side: BorderSide(color: AppResources.theme.dividerColor),
      backgroundColor: AppResources.theme.cardColor,
      labelStyle: AppResources.textTheme.labelLarge?.copyWith(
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
      mainAxisAlignment: MainAxisAlignment.start,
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

class _EmptyTargetState extends StatelessWidget {
  const _EmptyTargetState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'No devices, friends, or nearby receivers are ready yet. Try Scan QR or add files first.',
        textAlign: TextAlign.center,
        style: AppResources.textTheme.bodyMedium?.copyWith(
          color: AppResources.theme.colorScheme.onSurface.withValues(alpha: 0.62),
        ),
      ),
    );
  }
}
