import 'package:flutter/material.dart';

/// Wraps page changes in AnimatedSwitcher for smooth transitions
class OnboardingStepSwitcher extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const OnboardingStepSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return ScaleTransition(
          scale: animation,
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: KeyedSubtree(key: ValueKey(child), child: child),
    );
  }
}
