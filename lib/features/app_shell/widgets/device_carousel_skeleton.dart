import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space20),
        itemCount: 3,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(right: 12),
          child: SizedBox(
            width: 140,
            child: AppCard(
              elevated: true,
              padding: const EdgeInsets.all(AppTokens.space12),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppLoadingSkeleton(width: 48, height: 48, radius: 24),
                  SizedBox(height: AppTokens.space8),
                  AppLoadingSkeleton(height: 14, width: 80),
                  AppLoadingSkeleton(height: 12, width: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
