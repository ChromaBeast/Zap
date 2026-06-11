import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'device_card/zap_device_card_content.dart';
import 'device_card/zap_discovery_sweep_painter.dart';

enum ZapDeviceCardState { discovering, available, selected, receiving }

class ZapDeviceCard extends StatefulWidget {
  final String name;
  final String type; // phone, laptop, tablet
  final double signalStrength; // 0.0 to 1.0
  final String? distance;
  final String? availability;
  final ZapDeviceCardState state;
  final String? avatarImageUrl;
  final String? avatarInitials;
  final VoidCallback? onTap;
  final VoidCallback? onSendTap;

  const ZapDeviceCard({
    super.key,
    required this.name,
    required this.type,
    this.signalStrength = 1.0,
    this.distance,
    this.availability,
    this.state = ZapDeviceCardState.available,
    this.avatarImageUrl,
    this.avatarInitials,
    this.onTap,
    this.onSendTap,
  });

  @override
  State<ZapDeviceCard> createState() => _ZapDeviceCardState();
}

class _ZapDeviceCardState extends State<ZapDeviceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.pulseDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.state == ZapDeviceCardState.selected;
    final discovering = widget.state == ZapDeviceCardState.discovering;
    final receiving = widget.state == ZapDeviceCardState.receiving;
    final accent = receiving ? ZapTokens.signalGreen : ZapTokens.signalBlue;
    final deviceIcon = deviceIconFor(widget.type);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final glow = selected
            ? 0.34
            : widget.state == ZapDeviceCardState.available
                ? 0.12 + (_controller.value * 0.1)
                : receiving
                    ? 0.22 + (_controller.value * 0.12)
                    : 0.16;
        return MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedSlide(
            offset: Offset(0, (selected || _hovered ? -4 : 0) / 150),
            duration: ZapMotion.hoverDuration,
            curve: ZapMotion.ease,
            child: AnimatedScale(
              scale: selected ? 1.035 : 1,
              duration: ZapMotion.hoverDuration,
              curve: ZapMotion.spring,
              child: Container(
                width: 150,
                margin: const EdgeInsets.only(right: ZapTokens.space16),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(ZapTokens.r20),
                    child: Ink(
                      padding: const EdgeInsets.all(ZapTokens.space12),
                      decoration: BoxDecoration(
                        color: ZapTokens.elevatedFor(context),
                        borderRadius: BorderRadius.circular(ZapTokens.r20),
                        border: Border.all(
                          color: selected
                              ? ZapTokens.signalBlue
                              : ZapTokens.borderFor(context),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: glow),
                            blurRadius: selected ? 30 : 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          if (discovering)
                            Positioned.fill(
                              child: CustomPaint(
                                painter: ZapDiscoverySweepPainter(
                                  progress: _controller.value,
                                  color: ZapTokens.signalBlue,
                                ),
                              ),
                            ),
                          ZapDeviceCardContent(
                            name: widget.name,
                            type: widget.type,
                            signalStrength: widget.signalStrength,
                            distance: widget.distance,
                            availability: widget.availability ??
                                stateLabel(widget.state),
                            avatarImageUrl: widget.avatarImageUrl,
                            avatarInitials: widget.avatarInitials,
                            fallbackIcon: deviceIcon,
                            state: widget.state,
                            onSendTap: widget.onSendTap,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
