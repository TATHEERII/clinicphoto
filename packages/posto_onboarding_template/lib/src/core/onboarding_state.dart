import 'package:posto_onboarding_template/src/core/onboarding_step.dart';

class OnboardingState {
  final String orgName;
  final String fullName;
  final String phone;
  final String phoneDialCode;
  final String email;
  final String password;
  final String language;
  final String businessType;
  final bool isSoloOperator;
  final OnboardingStep step;
  final bool termsAccepted;
  final bool isOrgNameAvailable;
  final bool isEmailAvailable;
  final bool isCheckingOrgName;
  final bool isCheckingEmail;
  final String? orgNameCheckError;
  final String? emailCheckError;
  final bool draftRestoreFailed;

  const   OnboardingState({
    this.orgName = '',
    this.fullName = '',
    this.phone = '',
    this.phoneDialCode = '+92',
    this.email = '',
    this.password = '',
    this.language = '',
    this.businessType = '',
    this.isSoloOperator = false,
    this.step = OnboardingStep.language,
    this.termsAccepted = false,
    this.isOrgNameAvailable = true,
    this.isEmailAvailable = true,
    this.isCheckingOrgName = false,
    this.isCheckingEmail = false,
    this.orgNameCheckError,
    this.emailCheckError,
    this.draftRestoreFailed = false,
  });

  OnboardingState copyWith({
    String? orgName,
    String? fullName,
    String? phone,
    String? phoneDialCode,
    String? email,
    String? password,
    String? language,
    String? businessType,
    bool? isSoloOperator,
    OnboardingStep? step,
    bool? termsAccepted,
    bool? isOrgNameAvailable,
    bool? isEmailAvailable,
    bool? isCheckingOrgName,
    bool? isCheckingEmail,
    String? orgNameCheckError,
    String? emailCheckError,
    bool? draftRestoreFailed,
  }) {
    return OnboardingState(
      orgName: orgName ?? this.orgName,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      phoneDialCode: phoneDialCode ?? this.phoneDialCode,
      email: email ?? this.email,
      password: password ?? this.password,
      language: language ?? this.language,
      businessType: businessType ?? this.businessType,
      isSoloOperator: isSoloOperator ?? this.isSoloOperator,
      step: step ?? this.step,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      isOrgNameAvailable: isOrgNameAvailable ?? this.isOrgNameAvailable,
      isEmailAvailable: isEmailAvailable ?? this.isEmailAvailable,
      isCheckingOrgName: isCheckingOrgName ?? this.isCheckingOrgName,
      isCheckingEmail: isCheckingEmail ?? this.isCheckingEmail,
      orgNameCheckError: orgNameCheckError ?? this.orgNameCheckError,
      emailCheckError: emailCheckError ?? this.emailCheckError,
      draftRestoreFailed: draftRestoreFailed ?? this.draftRestoreFailed,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OnboardingState &&
           orgName == other.orgName &&
           password == other.password &&
           fullName == other.fullName &&
           phone == other.phone &&
          phoneDialCode == other.phoneDialCode &&
          email == other.email &&
          language == other.language &&
          businessType == other.businessType &&
          isSoloOperator == other.isSoloOperator &&
          step == other.step &&
          termsAccepted == other.termsAccepted &&
          isOrgNameAvailable == other.isOrgNameAvailable &&
          isEmailAvailable == other.isEmailAvailable &&
          isCheckingOrgName == other.isCheckingOrgName &&
          isCheckingEmail == other.isCheckingEmail &&
          orgNameCheckError == other.orgNameCheckError &&
          emailCheckError == other.emailCheckError &&
          draftRestoreFailed == other.draftRestoreFailed;

  @override
  int get hashCode =>
       orgName.hashCode ^
       password.hashCode ^
       fullName.hashCode ^
       phone.hashCode ^
      phoneDialCode.hashCode ^
      email.hashCode ^
      language.hashCode ^
      businessType.hashCode ^
      isSoloOperator.hashCode ^
      step.hashCode ^
      termsAccepted.hashCode ^
      isOrgNameAvailable.hashCode ^
      isEmailAvailable.hashCode ^
      isCheckingOrgName.hashCode ^
      isCheckingEmail.hashCode ^
      orgNameCheckError.hashCode ^
      emailCheckError.hashCode ^
      draftRestoreFailed.hashCode;
}
