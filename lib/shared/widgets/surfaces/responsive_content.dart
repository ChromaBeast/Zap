import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

enum AppWidthSize {
  compact,
  medium,
  expanded,
}

const double appCompactWidth = 700.0;
const double appSplitWidth = 980.0;
const double appExpandedWidth = 1100.0;

AppWidthSize appWidthSizeFor(double width) {
  if (width >= appExpandedWidth) return AppWidthSize.expanded;
  if (width >= appCompactWidth) return AppWidthSize.medium;
  return AppWidthSize.compact;
}

double appHorizontalPaddingFor(double width) {
  switch (appWidthSizeFor(width)) {
    case AppWidthSize.compact:
      return 16;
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

bool appUseSplitContent(double width) => width >= appSplitWidth;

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

double appSheetMaxWidth(BuildContext context) => 560;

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
        final resolvedPadding = padding ??
            EdgeInsets.symmetric(horizontal: appHorizontalPaddingFor(width));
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

class ConstrainedSheetChild extends StatelessWidget {
  final Widget child;

  const ConstrainedSheetChild({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: appSheetMaxWidth(context)),
        child: Padding(
          padding:
              EdgeInsets.symmetric(horizontal: appHorizontalPaddingFor(width)),
          child: child,
        ),
      ),
    );
  }
}
