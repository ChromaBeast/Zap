import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_status_chip.dart';

class ZapToast {
  const ZapToast._();

  static void show(
    BuildContext context,
    String message, {
    ZapStatus type = ZapStatus.pending,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => _ZapToastOverlay(message: message, type: type),
    );
    overlay.insert(entry);
    unawaited(Future<void>.delayed(duration, entry.remove));
  }
}

class _ZapToastOverlay extends StatefulWidget {
  const _ZapToastOverlay({required this.message, required this.type});

  final String message;
  final ZapStatus type;

  @override
  State<_ZapToastOverlay> createState() => _ZapToastOverlayState();
}

class _ZapToastOverlayState extends State<_ZapToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: ZapMotion.normal);
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: ZapMotion.spring));
    _fade = CurvedAnimation(parent: _controller, curve: ZapMotion.ease);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = switch (widget.type) {
      ZapStatus.success => ZapTokens.signalGreen,
      ZapStatus.warning => ZapTokens.signalAmber,
      ZapStatus.error => ZapTokens.signalRose,
      ZapStatus.pending => ZapTokens.signalBlue,
    };

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(ZapTokens.space16),
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 520),
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZapTokens.space16,
                    vertical: ZapTokens.space12,
                  ),
                  decoration: BoxDecoration(
                    color: ZapTokens.cardFor(context),
                    borderRadius: BorderRadius.circular(ZapTokens.r16),
                    boxShadow: ZapTokens.shadowMd,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(ZapTokens.rFull),
                          boxShadow: ZapTokens.glow(color, 12),
                        ),
                      ),
                      const SizedBox(width: ZapTokens.space12),
                      Flexible(
                        child: Text(
                          widget.message,
                          style: ZapTokens.bodyMd.copyWith(
                            color: ZapTokens.textFor(context),
                          ),
                        ),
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
  }
}
