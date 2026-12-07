import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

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
      return _surface(context, hovered: false, pressed: false, focused: false);
    }
    return AppPressable(
      onTap: onTap,
      builder: (context,
              {required hovered, required pressed, required focused}) =>
          _surface(
        context,
        hovered: hovered,
        pressed: pressed,
        focused: focused,
      ),
    );
  }

  Widget _surface(
    BuildContext context, {
    required bool hovered,
    required bool pressed,
    required bool focused,
  }) {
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
            _deviceTile(context),
            const SizedBox(width: 14),
            Expanded(child: _details(context)),
            Icon(Icons.chevron_right,
                size: 20, color: AppTokens.mutedTextFor(context)),
          ],
        ),
      ),
    );
  }

  Widget _deviceTile(BuildContext context) {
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

  Widget _details(BuildContext context) {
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
