enum OnboardingStep {
  language,
  accountDetails,
  businessType,
  operatorSetup,
  complete;

  String get label {
    switch (this) {
      case OnboardingStep.language:
        return 'Language';
      case OnboardingStep.accountDetails:
        return 'Account Details';
      case OnboardingStep.businessType:
        return 'Business Type';
      case OnboardingStep.operatorSetup:
        return 'Operator Setup';
      case OnboardingStep.complete:
        return 'Complete';
    }
  }
}
