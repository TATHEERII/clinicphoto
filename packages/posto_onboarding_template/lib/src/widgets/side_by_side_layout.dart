import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/responsive_metrics.dart';

class SideBySideLayout extends StatelessWidget {
  final Widget left;
  final Widget right;
  final double splitRatio;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisAlignment mainAxisAlignment;

  const SideBySideLayout({
    super.key,
    required this.left,
    required this.right,
    this.splitRatio = 0.45,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    if (!metrics.useSideBySideLayout) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [left, const SizedBox(height: 24), right],
      );
    }

    return Row(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisAlignment: mainAxisAlignment,
      children: [
        Expanded(flex: (splitRatio * 100).round(), child: left),
        const SizedBox(width: 48),
        Expanded(flex: ((1 - splitRatio) * 100).round(), child: right),
      ],
    );
  }
}
