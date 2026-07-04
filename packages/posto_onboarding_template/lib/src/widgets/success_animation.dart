import 'package:flutter/material.dart';

class SuccessAnimation extends StatelessWidget {
  final VoidCallback? onComplete;
  final Duration duration;

  const SuccessAnimation({
    super.key,
    this.onComplete,
    this.duration = const Duration(milliseconds: 800),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      onEnd: onComplete,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: const Icon(
              Icons.check_circle,
              size: 80,
              color: Colors.green,
            ),
          ),
        );
      },
    );
  }
}
