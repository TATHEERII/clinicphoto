import 'package:posto_onboarding_template/src/core/platform_detector.dart';

class OnboardingResult {
  final String orgName;
  final String businessType;
  final bool isMultiOperator;
  final String language;
  final List<String> selectedFeatures;
  final AppPlatform platform;

  const OnboardingResult({
    this.orgName = '',
    required this.businessType,
    required this.isMultiOperator,
    required this.language,
    required this.selectedFeatures,
    required this.platform,
  });
}
