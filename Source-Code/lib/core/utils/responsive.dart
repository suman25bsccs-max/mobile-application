import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

enum ScreenTier { compact, medium, expanded }

class Responsive {
  Responsive._();

  static ScreenTier tierOf(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppConstants.expandedBreakpoint) {
      return ScreenTier.expanded;
    }
    if (width >= AppConstants.compactBreakpoint) {
      return ScreenTier.medium;
    }
    return ScreenTier.compact;
  }

  static bool isCompact(BuildContext context) =>
      tierOf(context) == ScreenTier.compact;

  static bool isMedium(BuildContext context) =>
      tierOf(context) == ScreenTier.medium;

  static bool isExpanded(BuildContext context) =>
      tierOf(context) == ScreenTier.expanded;

  static int gridColumns(
    BuildContext context, {
    int compact = 1,
    int medium = 2,
    int expanded = 3,
  }) {
    switch (tierOf(context)) {
      case ScreenTier.compact:
        return compact;
      case ScreenTier.medium:
        return medium;
      case ScreenTier.expanded:
        return expanded;
    }
  }

  static EdgeInsets pagePadding(BuildContext context) {
    switch (tierOf(context)) {
      case ScreenTier.compact:
        return const EdgeInsets.fromLTRB(16, 12, 16, 24);
      case ScreenTier.medium:
        return const EdgeInsets.fromLTRB(24, 16, 24, 28);
      case ScreenTier.expanded:
        return const EdgeInsets.fromLTRB(32, 20, 32, 32);
    }
  }
}

class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppConstants.maxContentWidth,
        ),
        child: child,
      ),
    );
  }
}
