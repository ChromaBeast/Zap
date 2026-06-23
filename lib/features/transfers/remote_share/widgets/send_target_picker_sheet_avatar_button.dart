part of 'send_target_picker_sheet.dart';

class _TargetAvatarButton extends StatefulWidget {
  const _TargetAvatarButton({
    required this.avatar,
    required this.label,
    required this.onTap,
  });

  final Widget avatar;
  final String label;
  final VoidCallback onTap;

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
