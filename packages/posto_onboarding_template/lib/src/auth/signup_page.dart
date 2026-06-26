import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/localization/app_localization.dart';
import '../core/validators.dart';
import '../modules/business_module_template.dart';
import '../onboarding/business_type_page.dart';
import '../services/auth_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/step_indicator.dart';

class SignUpPage extends StatefulWidget {
  final List<BusinessModuleTemplate> modules;

  const SignUpPage({super.key, this.modules = const []});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  static const _draftKey = 'posto_signup_draft';

  final _formKey = GlobalKey<FormState>();
  final _orgNameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _orgNameFocusNode = FocusNode();

  bool _agreeToTerms = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  Future<void> _restoreDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final draft = prefs.getString(_draftKey);
    if (draft == null || draft.isEmpty) return;
    try {
      final data = draft.split('\n');
      if (data.length >= 6) {
        _orgNameController.text = data[0];
        _fullNameController.text = data[1];
        _phoneController.text = data[2];
        _emailController.text = data[3];
        _passwordController.text = data[4];
        _confirmPasswordController.text = data[5];
        _agreeToTerms = data[6] == 'true';
        setState(() {});
      }
    } catch (_) {
      // Ignore malformed drafts
    }
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _draftKey,
      [
        _orgNameController.text,
        _fullNameController.text,
        _phoneController.text,
        _emailController.text,
        _passwordController.text,
        _confirmPasswordController.text,
        _agreeToTerms.toString(),
      ].join('\n'),
    );
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }

  @override
  void dispose() {
    _orgNameController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _orgNameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.primaryColor),
          onPressed: _goToLogin,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                Icon(Icons.store, size: 64, color: theme.primaryColor),
                const SizedBox(height: 12),
                Text(
                  l10n.get('create_your_workspace'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.get('setup_organization'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 28),
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_errorMessage!)),
                        GestureDetector(
                          onTap: () => setState(() => _errorMessage = null),
                          child: const Icon(Icons.close, size: 18),
                        ),
                      ],
                    ),
                  ),
                CustomTextField(
                  controller: _orgNameController,
                  focusNode: _orgNameFocusNode,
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(l10n.get('admin_account')),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),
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
                CustomTextField(
                  controller: _phoneController,
                  label: l10n.get('phone'),
                  hint: l10n.get('phone_hint'),
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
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
                const SizedBox(height: 14),
                CustomTextField(
                  controller: _emailController,
                  label: l10n.get('email'),
                  hint: l10n.get('email_hint'),
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator:
                      (value) => AppValidators.validateEmail(value, l10n.get),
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
                      value: _agreeToTerms,
                      onChanged:
                          (value) =>
                              setState(() => _agreeToTerms = value ?? false),
                      activeColor: theme.primaryColor,
                    ),
                    Expanded(child: Text(l10n.get('agree_to_terms'))),
                  ],
                ),
                const SizedBox(height: 16),
                CustomButton(
                  text: l10n.get('create_workspace'),
                  isLoading: false,
                  icon: Icons.add_business,
                  onPressed: _handleSignUp,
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
                Text(
                  l10n.get('terms_of_service'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please agree to the Terms & Conditions'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Save draft before navigating
    await _saveDraft();

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => BusinessTypePage(
              modules:
                  widget.modules.isEmpty
                      ? DefaultBusinessModules.all()
                      : widget.modules,
              orgName: _orgNameController.text.trim(),
              fullName: _fullNameController.text.trim(),
              phone: _phoneController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
      ),
    ).then((_) {
      // When returning from BusinessTypePage, nothing to do — draft persists
    });
  }

  /// Returns to login and clears the draft and any stale session.
  Future<void> _goToLogin() async {
    await _clearDraft();
    AuthService().forceSignOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }
}
