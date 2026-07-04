import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/onboarding_step.dart';

class OnboardingIllustrations {
  static IconData getIcon(OnboardingStep step) {
    switch (step) {
      case OnboardingStep.language:
        return Icons.language;
      case OnboardingStep.accountDetails:
        return Icons.person_outline;
      case OnboardingStep.businessType:
        return Icons.store;
      case OnboardingStep.operatorSetup:
        return Icons.group;
      case OnboardingStep.complete:
        return Icons.check_circle;
    }
  }
}
