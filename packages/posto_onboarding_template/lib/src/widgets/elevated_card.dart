import 'package:flutter/material.dart';
import '../core/app_theme.dart';

/// Modern elevated card with hover effect
class ElevatedCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final bool showShadow;
  final bool animated;

  const ElevatedCard({
    super.key,
    required this.child,
    this.onTap,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.borderRadius,
    this.backgroundColor,
    this.showShadow = true,
    this.animated = true,
  });

  @override
  State<ElevatedCard> createState() => _ElevatedCardState();
}

class _ElevatedCardState extends State<ElevatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _elevationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _elevationAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onHover(bool hovering) {
    if (widget.animated) {
      setState(() => _isHovered = hovering);
      if (hovering) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final effectivePadding = widget.padding ?? const EdgeInsets.all(16);
    final effectiveBorderRadius =
        widget.borderRadius ?? BorderRadius.circular(16);
    final effectiveColor = widget.backgroundColor ?? AppColors.surface;

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _elevationAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + (_elevationAnimation.value - 1.0) * 0.02,
              child: Container(
                width: widget.width,
                height: widget.height,
                margin: widget.margin,
                padding: effectivePadding,
                decoration: BoxDecoration(
                  color: effectiveColor,
                  borderRadius: effectiveBorderRadius,
                  border: Border.all(
                    color:
                        _isHovered
                            ? AppColors.primary.withValues(alpha: 0.3)
                            : AppColors.outline,
                    width: _isHovered ? 2 : 1,
                  ),
                  boxShadow:
                      widget.showShadow
                          ? [
                            BoxShadow(
                              color:
                                  _isHovered
                                      ? Colors.black.withValues(alpha: 0.1)
                                      : Colors.black.withValues(alpha: 0.04),
                              blurRadius: _isHovered ? 20 : 10,
                              offset: Offset(0, _isHovered ? 8 : 4),
                            ),
                            BoxShadow(
                              color:
                                  _isHovered
                                      ? AppColors.primary.withValues(
                                        alpha: 0.05,
                                      )
                                      : Colors.transparent,
                              blurRadius: _isHovered ? 30 : 0,
                              offset: const Offset(0, 10),
                            ),
                          ]
                          : null,
                ),
                child: child,
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
