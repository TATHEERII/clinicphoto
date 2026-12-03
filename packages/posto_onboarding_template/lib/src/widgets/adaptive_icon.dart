import 'package:flutter/material.dart';

class AdaptiveIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  const AdaptiveIcon({
    super.key,
    required this.icon,
    this.size,
    this.color,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Icon(
      icon,
      size: size ?? 24,
      color: color ?? theme.primaryColor,
      semanticLabel: semanticLabel,
    );
  }
}
