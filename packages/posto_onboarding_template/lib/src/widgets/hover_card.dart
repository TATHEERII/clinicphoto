import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';

class HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double elevation;
  final Duration duration;
  final BorderRadius? borderRadius;

  const HoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.elevation = 2,
    this.duration = const Duration(milliseconds: 150),
    this.borderRadius,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;

  void _handleEnter(PointerEnterEvent event) => setState(() => _hovered = true);
  void _handleExit(PointerExitEvent event) => setState(() => _hovered = false);

  @override
  Widget build(BuildContext context) {
    if (!PlatformDetector.isDesktop) {
      return _buildCard(context, _hovered);
    }

    return MouseRegion(
      onEnter: _handleEnter,
      onExit: _handleExit,
      child: _buildCard(context, _hovered),
    );
  }

  Widget _buildCard(BuildContext context, bool hovered) {
    return AnimatedContainer(
      duration: widget.duration,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        boxShadow: [
          BoxShadow(
            color: Theme.of(
              context,
            ).shadowColor.withValues(alpha: hovered ? 0.15 : 0.0),
            blurRadius: hovered ? 14 : 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
          child: widget.child,
        ),
      ),
    );
  }
}
