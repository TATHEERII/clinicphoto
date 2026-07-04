import 'package:flutter/widgets.dart';

class ResponsiveBreakpoints {
  static const double mobile = 0;
  static const double tablet = 600;
  static const double desktop = 1024;
  static const double wideDesktop = 1440;
}

class ResponsiveMetrics {
  final double width;

  const ResponsiveMetrics(this.width);

  factory ResponsiveMetrics.of(BuildContext context) {
    return ResponsiveMetrics(MediaQuery.sizeOf(context).width);
  }

  bool get isMobile => width < ResponsiveBreakpoints.tablet;
  bool get isTablet =>
      width >= ResponsiveBreakpoints.tablet &&
      width < ResponsiveBreakpoints.desktop;
  bool get isDesktop => width >= ResponsiveBreakpoints.desktop;

  double get horizontalPadding {
    if (isMobile) return 16;
    if (isTablet) return 24;
    return 32;
  }

  int get gridCrossAxisCount {
    if (isMobile) return 1;
    if (isTablet) return 2;
    return 3;
  }

  bool get useSideBySideLayout => isDesktop;

  double get maxContentWidth {
    if (isMobile) return width;
    if (isTablet) return 900;
    return 1200;
  }
}
