import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_directional_icons.dart';

class AppDeviceCard extends StatelessWidget {
  final String name;
  final String meta;
  final IconData deviceIcon;
  final bool isReady;
  final VoidCallback? onTap;

  const AppDeviceCard({
    super.key,
    required this.name,
    required this.meta,
    required this.deviceIcon,
    required this.isReady,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (onTap == null) {
      return _DeviceCardSurface(
        hovered: false,
        pressed: false,
        focused: false,
        isReady: isReady,
        deviceIcon: deviceIcon,
        name: name,
        meta: meta,
      );
    }
    return AppPressable(
      onTap: onTap,
      builder: (context,
              {required hovered, required pressed, required focused}) =>
          _DeviceCardSurface(
        hovered: hovered,
        pressed: pressed,
        focused: focused,
        isReady: isReady,
        deviceIcon: deviceIcon,
        name: name,
        meta: meta,
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.isReady,
    required this.name,
    required this.meta,
  });

  final bool isReady;
  final String name;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final dotColor = isReady
        ? AppTokens.successFor(context)
        : AppTokens.mutedTextFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTokens.titleMd.copyWith(color: AppTokens.textFor(context)),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration:
                  BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.bodyMd
                    .copyWith(color: AppTokens.mutedTextFor(context)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.isReady,
    required this.deviceIcon,
  });

  final bool isReady;
  final IconData deviceIcon;

  @override
  Widget build(BuildContext context) {
    final tileColor = isReady
        ? (AppTokens.isDark(context)
            ? AppTokens.tealSignal.withValues(alpha: 0.16)
            : AppTokens.tintTeal)
        : AppTokens.elevatedFor(context);
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Icon(deviceIcon,
          size: 24,
          color: isReady
              ? AppTokens.textFor(context)
              : AppTokens.mutedTextFor(context)),
    );
  }
}

class _DeviceCardSurface extends StatelessWidget {
  const _DeviceCardSurface({
    required this.hovered,
    required this.pressed,
    required this.focused,
    required this.isReady,
    required this.deviceIcon,
    required this.name,
    required this.meta,
  });

  final bool hovered;
  final bool pressed;
  final bool focused;
  final bool isReady;
  final IconData deviceIcon;
  final String name;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: pressed ? 0.98 : 1,
      duration: AppMotion.hoverDuration,
      curve: AppMotion.ease,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
        decoration: BoxDecoration(
          color: AppTokens.cardFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r20),
          border: Border.all(
            color: focused
                ? AppTokens.accentFor(context)
                : hovered
                    ? AppTokens.borderFor(context)
                    : AppTokens.subtleBorderFor(context),
            width: focused ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            _DeviceTile(
              isReady: isReady,
              deviceIcon: deviceIcon,
            ),
            const SizedBox(width: 14),
            Expanded(
                child: _Details(
              isReady: isReady,
              name: name,
              meta: meta,
            )),
            Icon(AppDirectionalIcons.chevronRight,
                size: 20, color: AppTokens.mutedTextFor(context)),
          ],
        ),
      ),
    );
  }
}
