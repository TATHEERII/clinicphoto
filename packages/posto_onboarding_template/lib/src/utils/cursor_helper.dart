import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';

class CursorHelper {
  static Widget withPointer({required Widget child}) {
    if (!PlatformDetector.isDesktop) return child;
    return MouseRegion(cursor: SystemMouseCursors.click, child: child);
  }
}
