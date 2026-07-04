import 'package:flutter/services.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';

class HapticHelper {
  static void lightImpact() {
    if (!PlatformDetector.isMobile) return;
    HapticFeedback.lightImpact();
  }

  static void selectionClick() {
    if (!PlatformDetector.isMobile) return;
    HapticFeedback.selectionClick();
  }
}
