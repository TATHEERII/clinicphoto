import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posto_onboarding_template/src/core/onboarding_step.dart';
import 'package:posto_onboarding_template/src/core/onboarding_state.dart';
import 'package:posto_onboarding_template/src/services/secure_draft_storage.dart';

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  OnboardingNotifier._() : super(const OnboardingState()) {
    _restoreFromStorage();
  }

  static final OnboardingNotifier _instance = OnboardingNotifier._();
  static OnboardingNotifier get instance => _instance;

  final SecureDraftStorage _draftStorage = SecureDraftStorage();

  Future<void> _restoreFromStorage() async {
    try {
      final raw = await _draftStorage.getDraft();
      if (raw != null) {
        state = OnboardingState(
          orgName: raw['orgName'] as String? ?? '',
          fullName: raw['fullName'] as String? ?? '',
          phone: raw['phone'] as String? ?? '',
          email: raw['email'] as String? ?? '',
          language: raw['language'] as String? ?? '',
          businessType: raw['businessType'] as String? ?? '',
          isSoloOperator: raw['isSoloOperator'] as bool? ?? false,
          termsAccepted: raw['termsAccepted'] as bool? ?? false,
        );
      }
    } catch (_) {}
  }

  void update(OnboardingState state) {
    this.state = state;
  }

  void updateField({
    String? orgName,
    String? fullName,
    String? phone,
    String? email,
    String? password,
    String? language,
    String? businessType,
    bool? isSoloOperator,
    bool? termsAccepted,
    bool? isOrgNameAvailable,
    bool? isEmailAvailable,
    bool? isCheckingOrgName,
    bool? isCheckingEmail,
    String? orgNameCheckError,
    String? emailCheckError,
  }) {
    state = state.copyWith(
      orgName: orgName,
      fullName: fullName,
      phone: phone,
      email: email,
      password: password,
      language: language,
      businessType: businessType,
      isSoloOperator: isSoloOperator,
      termsAccepted: termsAccepted,
      isOrgNameAvailable: isOrgNameAvailable,
      isEmailAvailable: isEmailAvailable,
      isCheckingOrgName: isCheckingOrgName,
      isCheckingEmail: isCheckingEmail,
      orgNameCheckError: orgNameCheckError,
      emailCheckError: emailCheckError,
    );
  }

  bool nextStep() {
    final current = state.step;
    switch (current) {
      case OnboardingStep.language:
        if (state.language.isEmpty) return false;
        state = state.copyWith(step: OnboardingStep.accountDetails);
        break;
      case OnboardingStep.accountDetails:
        if (state.fullName.isEmpty ||
            state.email.isEmpty ||
            state.phone.isEmpty ||
            state.password.isEmpty) {
          return false;
        }
        state = state.copyWith(step: OnboardingStep.businessType);
        break;
      case OnboardingStep.businessType:
        if (state.businessType.isEmpty) return false;
        state = state.copyWith(step: OnboardingStep.operatorSetup);
        break;
      case OnboardingStep.operatorSetup:
        state = state.copyWith(step: OnboardingStep.complete);
        break;
      case OnboardingStep.complete:
        return false;
    }
    return true;
  }

  void goToStep(OnboardingStep step) {
    state = state.copyWith(step: step);
  }

  void reset() {
    state = state.copyWith(
      password: '',
      isOrgNameAvailable: true,
      isEmailAvailable: true,
      isCheckingOrgName: false,
      isCheckingEmail: false,
    );
  }
}

final onboardingStateProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>(
      (ref) => OnboardingNotifier.instance,
    );
