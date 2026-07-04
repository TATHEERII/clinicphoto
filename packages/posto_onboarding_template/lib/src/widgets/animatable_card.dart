import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../utils/cursor_helper.dart';

class AnimatableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final bool showShadow;

  const AnimatableCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.showShadow = true,
  });

  @override
  State<AnimatableCard> createState() => _AnimatableCardState();
}

class _AnimatableCardState extends State<AnimatableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _elevationAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AnimatableCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      if (widget.selected) {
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

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              button: widget.onTap != null,
              label: 'Selectable card',
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: effectiveBorderRadius,
                child: Container(
                  padding: effectivePadding,
                  decoration: BoxDecoration(
                    color: effectiveColor,
                    borderRadius: effectiveBorderRadius,
                    border: Border.all(
                      color:
                          widget.selected
                              ? AppColors.primary
                              : AppColors.outline,
                      width: widget.selected ? 2 : 1,
                    ),
                    boxShadow:
                        widget.showShadow
                            ? [
                              BoxShadow(
                                color:
                                    widget.selected
                                        ? AppColors.primary.withValues(
                                          alpha: 0.1,
                                        )
                                        : Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10 * _elevationAnimation.value,
                                offset: Offset(
                                  0,
                                  4 * _elevationAnimation.value,
                                ),
                              ),
                              BoxShadow(
                                color:
                                    widget.selected
                                        ? AppColors.primary.withValues(
                                          alpha: 0.05,
                                        )
                                        : Colors.black.withValues(alpha: 0.02),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                            : null,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: CursorHelper.withPointer(child: widget.child),
    );
  }
}
