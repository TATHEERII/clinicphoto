import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';

class AdaptiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool centerTitle;
  final bool automaticallyImplyLeading;

  const AdaptiveAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.leading,
    this.backgroundColor,
    this.foregroundColor,
    this.centerTitle = true,
    this.automaticallyImplyLeading = true,
  });

  @override
  Size get preferredSize {
    if (PlatformDetector.isDesktop) {
      return const Size.fromHeight(72);
    }
    return const Size.fromHeight(kToolbarHeight);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = PlatformDetector.isDesktop;
    final effectiveForeground =
        foregroundColor ?? Theme.of(context).colorScheme.onSurface;

    return AppBar(
      backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.surface,
      foregroundColor: effectiveForeground,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      title:
          titleWidget != null
              ? titleWidget!
              : Text(
                title ?? '',
                style: TextStyle(
                  fontSize: isDesktop ? 22 : 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
      actions: actions,
      leading: leading,
    );
  }
}
