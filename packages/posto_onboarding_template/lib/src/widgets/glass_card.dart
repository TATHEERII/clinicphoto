import 'dart:ui';
import 'package:flutter/material.dart';

/// Modern card with glassmorphism effect
class GlassCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final double blurSigma;
  final double opacity;
  final Color? backgroundColor;
  final Border? border;
  final bool showShadow;

  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius,
    this.blurSigma = 10.0,
    this.opacity = 0.8,
    this.backgroundColor,
    this.border,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectivePadding = padding ?? const EdgeInsets.all(20);
    final effectiveBorderRadius = borderRadius ?? BorderRadius.circular(20);

    Widget cardContent = Container(
      width: width,
      height: height,
      padding: effectivePadding,
      decoration: BoxDecoration(
        borderRadius: effectiveBorderRadius,
        border:
            border ??
            Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
        boxShadow:
            showShadow
                ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
                : null,
      ),
      child: ClipRRect(
        borderRadius: effectiveBorderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.white.withValues(alpha: opacity),
              borderRadius: effectiveBorderRadius,
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: cardContent);
    }

    return cardContent;
  }
}
