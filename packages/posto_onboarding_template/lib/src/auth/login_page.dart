import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/localization/app_localization.dart';
import '../core/responsive_metrics.dart';
import '../core/platform_page_route.dart';
import '../core/web_meta_tags.dart';
import '../assets/onboarding_illustrations.dart';
import '../services/auth_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/keyboard_actions.dart';
import '../widgets/adaptive_app_bar.dart';
import '../widgets/responsive_container.dart';
import '../widgets/platform_support_contact.dart';
import 'verification_prompt_page.dart';
import '../auth/offline_aware_org_loading_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  late final StreamSubscription<AuthState> _authSubscription;

  bool _isLoading = false;
  bool _isNavigating = false;
  bool _rememberMe = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _authSubscription = _authService.authStateChanges.listen(
      _handleAuthStateChange,
    );
    if (_authService.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _navigateToLoading());
    }
  }

  void _handleAuthStateChange(AuthState state) {
    if (state.event != AuthChangeEvent.initialSession) return;
    if (state.session == null || _isNavigating) return;

    _navigateToLoading();
  }

  Future<void> _navigateToLoading() async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      createOnboardingPageRoute(builder: (_) => const OfflineAwareOrgLoadingPage()),
    );
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _authService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      if (response.session == null) {
        setState(
          () => _errorMessage = 'Login succeeded but no session was created.',
        );
        return;
      }

      if (!mounted) return;
      _isNavigating = true;
      Navigator.pushReplacement(
        context,
        createOnboardingPageRoute(
          builder: (_) => const OfflineAwareOrgLoadingPage(),
        ),
      );
      return;
    } on AuthException catch (e) {
      if (!mounted) return;

      final errorMsg = e.message.toLowerCase();
      if (errorMsg.contains('email not confirmed') ||
          errorMsg.contains('email not verified')) {
        Navigator.pushReplacement(
          context,
          createPlatformPageRoute(
            builder:
                (_) => VerificationPromptPage(
                  email: _emailController.text.trim(),
                  isFirstTime: false,
                ),
          ),
        );
        return;
      }

      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage = 'An unexpected error occurred. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();

    final l10n = AppLocalizations.of(context);
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.get('forgot_password_enter_email')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.get('forgot_password_invalid')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.resetPassword(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.get('forgot_password_sent')),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.get('forgot_password_error')),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    WebMetaTags.setTitle('Posto POS - Login');
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final metrics = ResponsiveMetrics.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isNavigating) return;
        _isNavigating = true;
        Navigator.pushReplacementNamed(context, '/login');
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AdaptiveAppBar(title: l10n.get('login_title')),
          body: SafeArea(
            child: OnboardingKeyboardActions(
              onSubmit: _isLoading ? null : _handleLogin,
              onBack: () => Navigator.pushReplacementNamed(context, '/login'),
              child: ResponsiveContainer(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.horizontalPadding,
                ),
                child: FocusTraversalGroup(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            OnboardingIllustrations.getAuthIllustration(
                              size: 100,
                              color: theme.primaryColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.get('app_name'),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.primaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.get('login_title'),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 40),
                            if (_errorMessage != null)
                              Container(
                                padding: const EdgeInsets.all(12),
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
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
                                      onTap:
                                          () => setState(
                                            () => _errorMessage = null,
                                          ),
                                      child: const Icon(Icons.close, size: 18),
                                    ),
                                  ],
                                ),
                              ),
                            CustomTextField(
                              controller: _emailController,
                              label: l10n.get('email'),
                              hint: l10n.get('email_hint'),
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return l10n.get('email_required');
                                }
                                if (!RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+$',
                                ).hasMatch(value.trim())) {
                                  return l10n.get('email_invalid');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              controller: _passwordController,
                              label: l10n.get('password'),
                              hint: l10n.get('password_hint'),
                              prefixIcon: Icons.lock_outlined,
                              isPassword: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return l10n.get('password_required');
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                      value: _rememberMe,
                                      onChanged:
                                          (value) => setState(
                                            () => _rememberMe = value ?? false,
                                          ),
                                      activeColor: theme.primaryColor,
                                    ),
                                    Text(l10n.get('remember_me')),
                                  ],
                                ),
                                TextButton(
                                  onPressed:
                                      _isLoading ? null : _handleForgotPassword,
                                  child: Text(l10n.get('forgot_password')),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            CustomButton(
                              text: l10n.get('login_button'),
                              isLoading: _isLoading,
                              icon: Icons.login,
                              onPressed:
                                  _isLoading || _isNavigating
                                      ? null
                                      : _handleLogin,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(l10n.get('no_account')),
                                TextButton(
                                  onPressed: () {
                                    _isNavigating = true;
                                    Navigator.pushReplacementNamed(
                                      context,
                                      '/signup',
                                    );
                                  },
                                  child: Text(l10n.get('create_account')),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            PlatformSupportContact(
                              onMobile: 'https://wa.me/923008932525',
                              onDesktop: 'mailto:imranafmdc@gmail.com',
                              onWeb: 'mailto:imranafmdc@gmail.com',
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
        ),
      ),
    );
  }
}
