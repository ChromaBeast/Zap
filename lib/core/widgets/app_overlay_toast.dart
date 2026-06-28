import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_status_chip.dart';

class AppOverlayToast {
  const AppOverlayToast._();

  static void show(
    BuildContext context,
    String message, {
    AppStatus type = AppStatus.pending,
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
  final AppStatus type;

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
    _controller = AnimationController(vsync: this, duration: AppMotion.normal);
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.spring));
    _fade = CurvedAnimation(parent: _controller, curve: AppMotion.ease);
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
      AppStatus.success => AppTokens.signalGreen,
      AppStatus.warning => AppTokens.signalAmber,
      AppStatus.error => AppTokens.signalRose,
      AppStatus.pending => AppTokens.signalBlue,
    };

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 520),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space16,
                    vertical: AppTokens.space12,
                  ),
                  decoration: BoxDecoration(
                    color: AppTokens.cardFor(context),
                    borderRadius: BorderRadius.circular(AppTokens.r16),
                    boxShadow: AppTokens.shadowMd,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(AppTokens.rFull),
                          boxShadow: AppTokens.glow(color, 12),
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Flexible(
                        child: Text(
                          widget.message,
                          style: AppTokens.bodyMd.copyWith(
                            color: AppTokens.textFor(context),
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
