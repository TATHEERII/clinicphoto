import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:posto_onboarding_template/src/assets/onboarding_illustrations.dart';
import 'package:posto_onboarding_template/src/core/onboarding_notifier.dart';
import 'package:posto_onboarding_template/src/core/onboarding_step.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';
import 'package:posto_onboarding_template/src/core/platform_page_route.dart';
import 'package:posto_onboarding_template/src/core/web_meta_tags.dart';
import 'package:posto_onboarding_template/src/services/auth_service.dart';
import 'package:posto_onboarding_template/src/services/secure_draft_storage.dart';
import 'package:posto_onboarding_template/src/models/signup_draft_model.dart';
import 'package:posto_onboarding_template/src/core/localization/app_localization.dart';
import 'package:posto_onboarding_template/src/core/validators.dart';
import 'package:posto_onboarding_template/src/onboarding/business_type_page.dart';
import 'package:posto_onboarding_template/src/core/template_app.dart';
import 'package:posto_onboarding_template/src/widgets/adaptive_app_bar.dart';
import 'package:posto_onboarding_template/src/widgets/availability_indicator.dart';
import 'package:posto_onboarding_template/src/widgets/custom_button.dart';
import 'package:posto_onboarding_template/src/widgets/custom_text_field.dart';
import 'package:posto_onboarding_template/src/widgets/form_field_group.dart';
import 'package:posto_onboarding_template/src/widgets/step_indicator.dart';
import 'package:posto_onboarding_template/src/widgets/password_strength_indicator.dart';
import 'package:posto_onboarding_template/src/widgets/side_by_side_layout.dart';
import 'package:posto_onboarding_template/src/widgets/responsive_container.dart';
import 'package:posto_onboarding_template/src/utils/haptic_helper.dart';
import 'package:posto_onboarding_template/src/widgets/keyboard_actions.dart';

class OnboardingAccountPage extends ConsumerStatefulWidget {
  const OnboardingAccountPage({super.key});

  @override
  ConsumerState<OnboardingAccountPage> createState() =>
      _OnboardingAccountPageState();
}

class _OnboardingAccountPageState extends ConsumerState<OnboardingAccountPage> {
  late final TextEditingController _orgNameController;
  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  final _formKey = GlobalKey<FormState>();
  final _draftStorage = SecureDraftStorage();
  Timer? _orgNameDebounce;
  Timer? _emailDebounce;
  int _orgNameCheckSeq = 0;
  int _emailCheckSeq = 0;
  bool _isSubmitting = false;
  bool _attemptedSubmit = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(onboardingStateProvider);
    _orgNameController = TextEditingController(text: s.orgName);
    _fullNameController = TextEditingController(text: s.fullName);
    _phoneController = TextEditingController(text: s.phone);
    _emailController = TextEditingController(text: s.email);
    _passwordController = TextEditingController(text: s.password);
    _confirmPasswordController = TextEditingController(text: '');

    _confirmPasswordController.addListener(_onConfirmPasswordChanged);

    _orgNameController.addListener(_onOrgNameChanged);
    _fullNameController.addListener(_onFieldChanged);
    _phoneController.addListener(_onFieldChanged);
    _emailController.addListener(_onEmailChanged);
    _passwordController.addListener(_onFieldChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _populateControllersFromState();
      // Re-run availability checks for any values restored from a draft so
      // stale "available" defaults don't mask an already-taken name/email.
      if (_orgNameController.text.trim().length >= 2) _onOrgNameChanged();
      final restoredEmail = _emailController.text.trim();
      if (restoredEmail.contains('@') && restoredEmail.length >= 5) {
        _onEmailChanged();
      }
      ref.read(onboardingStateProvider.notifier).goToStep(
        OnboardingStep.accountDetails,
      );
    });
  }

  void _populateControllersFromState() {
    if (!mounted) return;
    final s = ref.read(onboardingStateProvider);
    _setSafeText(_orgNameController, s.orgName);
    _setSafeText(_fullNameController, s.fullName);
    _setSafeText(_phoneController, s.phone);
    _setSafeText(_emailController, s.email);
    _setSafeText(_passwordController, s.password);
  }

  void _setSafeText(TextEditingController controller, String value) {
    if (controller.text != value) {
      controller.removeListener(_onOrgNameChanged);
      controller.removeListener(_onFieldChanged);
      controller.removeListener(_onEmailChanged);
      controller.value = controller.value.copyWith(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
      controller.addListener(_isOrgNameController(controller)
          ? _onOrgNameChanged
          : _isEmailController(controller)
              ? _onEmailChanged
              : _onFieldChanged);
    }
  }

  bool _isOrgNameController(TextEditingController c) =>
      c == _orgNameController;
  bool _isEmailController(TextEditingController c) =>
      c == _emailController;

  void _onOrgNameChanged() {
    _syncToNotifier();
    _saveDraft();
    _emailDebounce?.cancel();
    _orgNameDebounce?.cancel();
    _orgNameDebounce = Timer(
      const Duration(milliseconds: 400),
      _checkOrgNameAvailability,
    );
  }

  void _onEmailChanged() {
    _syncToNotifier();
    _saveDraft();
    _orgNameDebounce?.cancel();
    _emailDebounce?.cancel();
    _emailDebounce = Timer(
      const Duration(milliseconds: 400),
      _checkEmailAvailability,
    );
  }

  void _onFieldChanged() {
    _syncToNotifier();
    _saveDraft();
    _orgNameDebounce?.cancel();
    _emailDebounce?.cancel();
    if (_attemptedSubmit) {
      _formKey.currentState?.validate();
    }
  }

  void _onConfirmPasswordChanged() {
    if (_attemptedSubmit) {
      _formKey.currentState?.validate();
    }
  }

  Future<void> _checkOrgNameAvailability() async {
    final name = _orgNameController.text.trim();
    if (name.length < 2) {
      _orgNameCheckSeq++;
      ref
          .read(onboardingStateProvider.notifier)
          .updateField(
            isOrgNameAvailable: true,
            isCheckingOrgName: false,
            orgNameCheckError: null,
          );
      return;
    }
    final currentSeq = ++_orgNameCheckSeq;
    ref
        .read(onboardingStateProvider.notifier)
        .updateField(isCheckingOrgName: true, orgNameCheckError: null);
    try {
      final available = await AuthService().isOrgNameAvailable(name);
      if (currentSeq == _orgNameCheckSeq && mounted) {
        ref
            .read(onboardingStateProvider.notifier)
            .updateField(
              isOrgNameAvailable: available,
              isCheckingOrgName: false,
              orgNameCheckError: null,
            );
      }
    } catch (_) {
      if (currentSeq == _orgNameCheckSeq && mounted) {
        final l10n = AppLocalizations.of(context);
        ref.read(onboardingStateProvider.notifier).updateField(
          // Don't block signup on a transient check failure; let the server
          // decide. Surface the error so the user knows it wasn't verified.
          isCheckingOrgName: false,
          isOrgNameAvailable: true,
          orgNameCheckError: l10n.get('availability_check_failed'),
        );
      }
    }
  }

  Future<void> _checkEmailAvailability() async {
    final email = _emailController.text.trim();
    if (!email.contains('@') || email.length < 5) {
      _emailCheckSeq++;
      ref
          .read(onboardingStateProvider.notifier)
          .updateField(
            isEmailAvailable: true,
            isCheckingEmail: false,
            emailCheckError: null,
          );
      return;
    }
    final currentSeq = ++_emailCheckSeq;
    ref
        .read(onboardingStateProvider.notifier)
        .updateField(isCheckingEmail: true, emailCheckError: null);
    try {
      final available = await AuthService().isEmailAvailable(email);
      if (currentSeq == _emailCheckSeq && mounted) {
        ref
            .read(onboardingStateProvider.notifier)
            .updateField(
              isEmailAvailable: available,
              isCheckingEmail: false,
              emailCheckError: null,
            );
      }
    } catch (_) {
      if (currentSeq == _emailCheckSeq && mounted) {
        final l10n = AppLocalizations.of(context);
        ref.read(onboardingStateProvider.notifier).updateField(
          isCheckingEmail: false,
          isEmailAvailable: true,
          emailCheckError: l10n.get('availability_check_failed'),
        );
      }
    }
  }

  void _syncToNotifier() {
    ref
        .read(onboardingStateProvider.notifier)
        .updateField(
          orgName: _orgNameController.text.trim(),
          fullName: _fullNameController.text.trim(),
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  Future<void> _saveDraft() async {
    final s = ref.read(onboardingStateProvider);
    final draft = SignupDraft(
      orgName: s.orgName,
      fullName: s.fullName,
      phone: s.phone,
      phoneDialCode: s.phoneDialCode,
      email: s.email,
      language: s.language,
      businessType: s.businessType,
      isSoloOperator: s.isSoloOperator,
      termsAccepted: s.termsAccepted,
    );
    await _draftStorage.saveDraft(draft.toMap());
  }

  @override
  void dispose() {
    _orgNameDebounce?.cancel();
    _emailDebounce?.cancel();
    _orgNameController
      ..removeListener(_onOrgNameChanged)
      ..dispose();
    _fullNameController
      ..removeListener(_onFieldChanged)
      ..dispose();
    _phoneController
      ..removeListener(_onFieldChanged)
      ..dispose();
    _emailController
      ..removeListener(_onEmailChanged)
      ..dispose();
    _passwordController
      ..removeListener(_onFieldChanged)
      ..dispose();
    _confirmPasswordController
      ..removeListener(_onConfirmPasswordChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WebMetaTags.setTitle('Posto POS - Create Workspace');
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(onboardingStateProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AdaptiveAppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.primaryColor),
          onPressed: _goToLogin,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: ResponsiveContainer(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SideBySideLayout(
              left: OnboardingIllustrations.getAuthIllustration(
                size: 120,
                color: theme.primaryColor,
              ),
              right: OnboardingKeyboardActions(
                onSubmit: () => _handleSignUp(context),
                onBack: _goToLogin,
                child: FocusTraversalGroup(
                  child: Form(
                    key: _formKey,
                    child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 24),
                      StepIndicator(
                        currentStep: 0,
                        totalSteps: 3,
                        labels: [
                          l10n.get('account_details'),
                          l10n.get('business_type'),
                          l10n.get('operator_setup'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.get('setup_organization'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 28),
                      CustomTextField(
                        controller: _orgNameController,
                        label: l10n.get('org_name'),
                        hint: l10n.get('org_name_hint'),
                        prefixIcon: Icons.business,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.get('org_name_required');
                          }
                          if (value.trim().length < 2) {
                            return l10n.get('org_name_min_length');
                          }
                          return null;
                        },
                      ),
                      AvailabilityIndicator(
                        isChecking: state.isCheckingOrgName,
                        isAvailable: state.isOrgNameAvailable,
                        hasContent: _orgNameController.text.trim().length >= 2,
                        error: state.orgNameCheckError,
                      ),
                      const SizedBox(height: 14),
                      FormFieldGroup(label: l10n.get('admin_account')),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _fullNameController,
                        label: l10n.get('your_full_name'),
                        hint: l10n.get('full_name_hint'),
                        prefixIcon: Icons.person_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.get('full_name_required');
                          }
                          if (value.trim().length < 2) {
                            return l10n.get('full_name_min_length');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CountryCodePicker(
                            initialSelection: 'PK',
                            favorite: const ['+92', 'PK'],
                            onChanged: (country) {
                              final dialCode = country.dialCode;
                              if (dialCode != null) {
                                ref
                                    .read(onboardingStateProvider.notifier)
                                    .updateField(phoneDialCode: dialCode);
                                _saveDraft();
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: CustomTextField(
                              controller: _phoneController,
                              label: l10n.get('phone'),
                              hint: l10n.get('phone_hint'),
                              keyboardType: TextInputType.phone,
                              inputFormatters: const [PhoneInputFormatter()],
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return l10n.get('phone_required');
                                }
                                if (value.trim().length < 10) {
                                  return l10n.get('phone_invalid');
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _emailController,
                        label: l10n.get('email'),
                        hint: l10n.get('email_hint'),
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator:
                            (value) =>
                                AppValidators.validateEmail(value, l10n.get),
                      ),
                      AvailabilityIndicator(
                        isChecking: state.isCheckingEmail,
                        isAvailable: state.isEmailAvailable,
                        hasContent: _emailController.text.trim().length >= 5,
                        error: state.emailCheckError,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _passwordController,
                        label: l10n.get('password'),
                        hint: l10n.get('password_hint'),
                        prefixIcon: Icons.lock_outlined,
                        isPassword: true,
                        validator:
                            (value) =>
                                AppValidators.validatePassword(value, l10n.get),
                      ),
                      const SizedBox(height: 8),
                      PasswordStrengthIndicator(
                        password: _passwordController.text,
                        locale: l10n.locale.languageCode,
                        showRequirements: true,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        controller: _confirmPasswordController,
                        label: l10n.get('confirm_password'),
                        hint: l10n.get('confirm_password_hint'),
                        prefixIcon: Icons.lock_outlined,
                        isPassword: true,
                        validator:
                            (value) => AppValidators.validateConfirmPassword(
                              value,
                              l10n.get,
                              _passwordController.text,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: state.termsAccepted,
                            onChanged:
                                (v) => ref
                                    .read(onboardingStateProvider.notifier)
                                    .updateField(termsAccepted: v ?? false),
                            activeColor: theme.primaryColor,
                          ),
                          Expanded(child: Text(l10n.get('agree_to_terms'))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: l10n.get('create_workspace'),
                        isLoading: _isSubmitting,
                        icon: Icons.add_business,
                        onPressed:
                            _isSubmitting ? null : () => _handleSignUp(context),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(l10n.get('already_have_account')),
                          TextButton(
                            onPressed: _goToLogin,
                            child: Text(l10n.get('sign_in')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () async {
                          final url = PostoOnboardingTemplate.termsUrlOf(
                            context,
                          );
                          if (url != null && url.isNotEmpty) {
                            final uri = Uri.parse(url);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode:
                                    PlatformDetector.isMobile
                                        ? LaunchMode.inAppBrowserView
                                        : LaunchMode.externalApplication,
                              );
                            }
                          }
                        },
                        child: Semantics(
                          button: true,
                          label: l10n.get('terms_of_service'),
                          child: Text(
                            l10n.get('terms_of_service'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 11,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  Future<void> _handleSignUp(BuildContext context) async {
    if (_isSubmitting) return;
    HapticHelper.selectionClick();
    setState(() => _attemptedSubmit = true);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      if (!ref.read(onboardingStateProvider).termsAccepted) {
        if (context.mounted) {
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.get('terms_agree_required')),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      if (!ref.read(onboardingStateProvider).isOrgNameAvailable) {
        if (context.mounted) {
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.get('org_name_unavailable')),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      if (!ref.read(onboardingStateProvider).isEmailAvailable) {
        if (context.mounted) {
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.get('email_already_registered')),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      final authService = AuthService();
      try {
        final state = ref.read(onboardingStateProvider);
        // Normalize the phone number: strip any country code that duplicates
        // the selected dial code, and drop a leading national trunk '0'.
        final dialDigits = state.phoneDialCode.replaceAll(
          RegExp(r'[^0-9]'),
          '',
        );
        var digits = state.phone.replaceAll(RegExp(r'[^0-9]'), '');
        if (dialDigits.isNotEmpty && digits.startsWith(dialDigits)) {
          digits = digits.substring(dialDigits.length);
        } else if (digits.startsWith('0')) {
          digits = digits.substring(1);
        }
        final fullPhone = '$state.phoneDialCode$digits';
        await authService.signUpWithEmail(
          email: state.email,
          password: state.password,
          data: {
            'full_name': state.fullName,
            'phone': fullPhone,
            'org_name': state.orgName,
          },
        );
        await _draftStorage.clearDraft();
        // Advance the wizard step only after the account was created.
        ref
            .read(onboardingStateProvider.notifier)
            .goToStep(OnboardingStep.businessType);
      } on AuthApiException catch (e) {
        final code = e.code?.toLowerCase() ?? '';
        if (code.contains('already') ||
            code.contains('exists') ||
            code.contains('duplicate') ||
            code.contains('user_already_exists') ||
            code.contains('forbidden') ||
            code.contains('conflict')) {
          if (context.mounted) {
            final l10n = AppLocalizations.of(context);
            ref
                .read(onboardingStateProvider.notifier)
                .updateField(isEmailAvailable: false, isCheckingEmail: false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.get('email_already_registered')),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
        rethrow;
      }

      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        createPlatformPageRoute(builder: (_) => const BusinessTypePage()),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _goToLogin() async {
    FocusScope.of(context).unfocus();
    AuthService().forceSignOut();
    await _draftStorage.clearDraft();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }
}