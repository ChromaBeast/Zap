import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

/// Skeleton shown while services are initialising.
class DeviceCarouselSkeleton extends StatelessWidget {
  const DeviceCarouselSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
        itemCount: 3,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SizedBox(
            width: 140,
            child: ZapCard(
              elevated: true,
              padding: const EdgeInsets.all(ZapTokens.space12),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ZapLoadingSkeleton(width: 48, height: 48, radius: 24),
                  SizedBox(height: ZapTokens.space8),
                  ZapLoadingSkeleton(height: 14, width: 80),
                  ZapLoadingSkeleton(height: 12, width: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
