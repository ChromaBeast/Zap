import 'dart:math' as math;

import 'package:flutter/material.dart';

enum AppWidthSize {
  compact,
  medium,
  expanded,
}

AppWidthSize appWidthSizeFor(double width) {
  if (width >= 1100) return AppWidthSize.expanded;
  if (width >= 700) return AppWidthSize.medium;
  return AppWidthSize.compact;
}

double appHorizontalPaddingFor(double width) {
  switch (appWidthSizeFor(width)) {
    case AppWidthSize.compact:
      return 20;
    case AppWidthSize.medium:
      return 28;
    case AppWidthSize.expanded:
      return 32;
  }
}

double appContentMaxWidthFor(double width) {
  switch (appWidthSizeFor(width)) {
    case AppWidthSize.compact:
      return width;
    case AppWidthSize.medium:
      return 840;
    case AppWidthSize.expanded:
      return 1180;
  }
}

double appContentMaxWidth(double width) => appContentMaxWidthFor(width);

bool appUseSplitContent(double width) => width >= 980;

bool appUsesTwoPaneLayout(double width) => appUseSplitContent(width);

int appAdaptiveGridCount(
  double width, {
  int minCount = 4,
  int maxCount = 6,
  double minTileWidth = 84,
}) {
  final availableWidth =
      math.max(0, width - (appHorizontalPaddingFor(width) * 2));
  final byWidth = (availableWidth ~/ minTileWidth).clamp(minCount, maxCount);

  switch (appWidthSizeFor(width)) {
    case AppWidthSize.compact:
      return minCount;
    case AppWidthSize.medium:
      return math.min(math.max(minCount + 1, minCount), byWidth);
    case AppWidthSize.expanded:
      return math.max(byWidth, math.min(maxCount, minCount + 2));
  }
}

int appTargetGridColumns(double width) => appAdaptiveGridCount(width);

class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.padding,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final resolvedPadding =
            padding ?? EdgeInsets.symmetric(horizontal: appHorizontalPaddingFor(width));
        final resolvedMaxWidth = maxWidth ?? appContentMaxWidthFor(width);

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: resolvedMaxWidth),
            child: Padding(
              padding: resolvedPadding,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
