import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/widgets.dart';

enum AppPlatform { mobile, desktop, web }

class PlatformDetector {
  static AppPlatform get current {
    if (kIsWeb) return AppPlatform.web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return AppPlatform.mobile;
      default:
        return AppPlatform.desktop;
    }
  }

  static bool get isDesktop => current == AppPlatform.desktop;
  static bool get isMobile => current == AppPlatform.mobile;
  static bool get isWeb => current == AppPlatform.web;
}
