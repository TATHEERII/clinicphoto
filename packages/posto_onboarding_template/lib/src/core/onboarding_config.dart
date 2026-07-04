import 'package:posto_onboarding_template/src/core/platform_detector.dart';

class OnboardingPlatformConfig {
  final bool enableBiometricLogin;
  final bool showPasswordStrength;
  final Duration loadingDelay;
  final String supportWhatsAppNumber;
  final String supportEmail;

  const OnboardingPlatformConfig({
    this.enableBiometricLogin = false,
    this.showPasswordStrength = true,
    this.loadingDelay = const Duration(milliseconds: 800),
    this.supportWhatsAppNumber = '',
    this.supportEmail = '',
  });

  const OnboardingPlatformConfig.initial()
    : enableBiometricLogin = false,
      showPasswordStrength = true,
      loadingDelay = const Duration(milliseconds: 800),
      supportWhatsAppNumber = '',
      supportEmail = '';
}

class AndroidOnboardingConfig extends OnboardingPlatformConfig {
  const AndroidOnboardingConfig({
    super.enableBiometricLogin = true,
    super.showPasswordStrength = true,
    super.loadingDelay = const Duration(milliseconds: 600),
    super.supportWhatsAppNumber,
    super.supportEmail,
  });
}

class WindowsOnboardingConfig extends OnboardingPlatformConfig {
  const WindowsOnboardingConfig({
    super.enableBiometricLogin = false,
    super.showPasswordStrength = true,
    super.loadingDelay = const Duration(milliseconds: 400),
    super.supportWhatsAppNumber,
    super.supportEmail,
  });
}

class WebOnboardingConfig extends OnboardingPlatformConfig {
  const WebOnboardingConfig({
    super.enableBiometricLogin = false,
    super.showPasswordStrength = true,
    super.loadingDelay = const Duration(milliseconds: 300),
    super.supportWhatsAppNumber,
    super.supportEmail,
  });
}

class OnboardingConfigFactory {
  static OnboardingPlatformConfig create(AppPlatform platform) {
    switch (platform) {
      case AppPlatform.mobile:
        return const AndroidOnboardingConfig();
      case AppPlatform.desktop:
        return const WindowsOnboardingConfig();
      case AppPlatform.web:
        return const WebOnboardingConfig();
    }
  }
}
