import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';
import 'package:posto_onboarding_template/src/widgets/animatable_card.dart';
import 'package:posto_onboarding_template/src/widgets/hover_card.dart';

class PlatformCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  const PlatformCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    if (PlatformDetector.isDesktop) {
      return HoverCard(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(padding: padding, child: child),
      );
    }

    return AnimatableCard(
      onTap: onTap,
      selected: selected,
      borderRadius: borderRadius,
      padding: padding,
      child: child,
    );
  }
}
