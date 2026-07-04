import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/responsive_metrics.dart';

class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;
  final bool useSliver;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
    this.useSliver = false,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final keyboardOpen = viewInsets.bottom > 0;
    final effectiveMaxWidth = maxWidth ?? metrics.maxContentWidth;
    final effectivePadding =
        padding ??
        EdgeInsets.symmetric(
          horizontal: metrics.horizontalPadding,
          vertical: keyboardOpen ? 8 : 16,
        );

    final constrained = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: effectiveMaxWidth),
      child: Padding(padding: effectivePadding, child: child),
    );

    if (!useSliver) return constrained;
    return SliverToBoxAdapter(child: constrained);
  }
}
