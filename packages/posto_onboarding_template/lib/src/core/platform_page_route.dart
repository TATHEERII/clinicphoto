import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import './onboarding_step_switcher.dart';

PageRoute createPlatformPageRoute({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final isWindows = !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

  if (isAndroid) {
    return MaterialPageRoute(builder: builder, settings: settings);
  }

  if (isWindows) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeOutCubic;
        final scaleAnimation = Tween<double>(
          begin: 0.8,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: curve));
        return ScaleTransition(scale: scaleAnimation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  return PageRouteBuilder(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
    transitionDuration: const Duration(milliseconds: 200),
  );
}

PageRoute createOnboardingPageRoute({
  required WidgetBuilder builder,
  RouteSettings? settings,
}) {
  return PageRouteBuilder(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) {
      final child = builder(context);
      return OnboardingStepSwitcher(child: child);
    },
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = FadeTransition(opacity: animation, child: child);
      return ScaleTransition(scale: animation, child: fade);
    },
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
  );
}
