import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/app_theme.dart';
import '../core/platform_page_route.dart';
import '../auth/offline_aware_org_loading_page.dart';
import '../core/web_meta_tags.dart';
import '../services/auth_service.dart';
import '../services/locale_state.dart';
import '../onboarding/onboarding_language_page.dart';
import '../auth/email_confirmed_page.dart';
import '../auth/continue_onboarding_page.dart';
import '../auth/reset_password_page.dart';
import '../auth/login_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  late final StreamSubscription<AuthState> _authSubscription;
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarBrightness: Brightness.light),
    );
    _authSubscription = _authService.authStateChanges.listen(
      _handleAuthStateChange,
    );
    _handlePasswordRecovery();
    _handleEmailConfirmation();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final localeState = LocaleState();
    await localeState.load();
    if (!mounted) return;

    final uri = Uri.base;

    if (_authService.isPasswordRecoveryCallback(uri)) {
      await _authService.exchangeRecoveryCode(uri);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          createPlatformPageRoute(builder: (_) => const ResetPasswordPage()),
        );
      });
      return;
    }

    // Don't show language page if there's a password recovery or email confirmation in URL
    if (uri.hasFragment || uri.queryParameters.containsKey('type')) {
      final fragmentParams =
          uri.hasFragment
              ? Uri.splitQueryString(uri.fragment)
              : <String, String>{};
      final type = fragmentParams['type'] ?? uri.queryParameters['type'];

      // Let password recovery and email confirmation handlers take precedence
      if (type == 'recovery' ||
          type == 'signup' ||
          type == 'email_confirmed' ||
          fragmentParams['error'] == 'access_denied') {
        return;
      }
    }

    if (!localeState.hasLocale) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          createPlatformPageRoute(
            builder: (_) => const OnboardingLanguagePage(isFirstLaunch: true),
          ),
        );
      });
    } else {
      _checkAuthState();
    }
  }

  Future<void> _handlePasswordRecovery() async {
    final uri = Uri.base;
    final params = uri.queryParameters;

    final hasError =
        params.containsKey('error') && params['error'] == 'access_denied';
    final isRecoveryType = params['type'] == 'recovery';

    if (uri.hasFragment && (hasError || isRecoveryType)) {
      final fragment = uri.fragment;
      final fragmentParams = Uri.splitQueryString(fragment);

      final recoveryType = fragmentParams['type'] ?? params['type'];
      final hasRecoveryError =
          fragmentParams['error'] == 'access_denied' ||
          fragmentParams['error_code'] == 'otp_expired';

      if (recoveryType == 'recovery' || hasRecoveryError) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              createPlatformPageRoute(
                builder: (_) => const ResetPasswordPage(),
              ),
            );
          }
        });
        return;
      }
    }

    if (isRecoveryType && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            createPlatformPageRoute(builder: (_) => const ResetPasswordPage()),
          );
        }
      });
    }
  }

  Future<void> _handleEmailConfirmation() async {
    final uri = Uri.base;
    final params = uri.queryParameters;

    // Check for signup confirmation in URL fragment
    final isSignupType = params['type'] == 'signup';

    if (uri.hasFragment) {
      final fragment = uri.fragment;
      final fragmentParams = Uri.splitQueryString(fragment);

      final confirmationType = fragmentParams['type'] ?? params['type'];
      final hasRefreshToken = fragmentParams.containsKey('refresh_token');

      // type=signup with a valid token means email was confirmed
      if ((confirmationType == 'signup' ||
              confirmationType == 'email_confirmed') &&
          hasRefreshToken) {
        final email = fragmentParams['email'] ?? '';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              createPlatformPageRoute(
                builder: (_) => EmailConfirmedPage(email: email),
              ),
            );
          }
        });
        return;
      }
    }

    if (isSignupType && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            createPlatformPageRoute(
              builder: (_) => EmailConfirmedPage(email: params['email'] ?? ''),
            ),
          );
        }
      });
    }
  }

  void _handleAuthStateChange(AuthState state) {
    if (state.event == AuthChangeEvent.passwordRecovery) {
      Future.delayed(Duration.zero, () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            createPlatformPageRoute(builder: (_) => const ResetPasswordPage()),
          );
        }
      });
      return;
    }

    if ((state.event == AuthChangeEvent.signedIn ||
            state.event == AuthChangeEvent.tokenRefreshed) &&
        !_authService.shouldSuppressNavigation) {
      // Check if this is a fresh sign-in after email confirmation.
      // On web, Supabase SDK processes the URL fragment and fires signedIn,
      // so by the time we get here, the fragment is already consumed.
      // We detect this by checking if the user has no organizations yet.
      final user = state.session?.user;

      // Check URL for confirmation fragments (race-safe: SDK may not have consumed it yet)
      final uri = Uri.base;
      if (uri.hasFragment) {
        final fragmentParams = Uri.splitQueryString(uri.fragment);
        final confirmationType = fragmentParams['type'] ?? '';
        if ((confirmationType == 'signup' ||
                confirmationType == 'email_confirmed') &&
            fragmentParams.containsKey('refresh_token')) {
          final email = fragmentParams['email'] ?? user?.email ?? '';
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.pushReplacement(
                context,
                createPlatformPageRoute(
                  builder: (_) => EmailConfirmedPage(email: email),
                ),
              );
            }
          });
          return;
        }
      }

      // Fallback: if the user's email was just confirmed (no orgs yet),
      // route to continue-onboarding
      if (user != null && user.emailConfirmedAt != null) {
        _checkAndRedirectAfterConfirmation();
      } else if (user != null && user.emailConfirmedAt == null) {
        // User is signed in but email not confirmed (e.g. via PKCE flow
        // where session is automatically created after confirmation).
        // This shouldn't happen normally, but guard against it.
      }
    }
  }

  /// After email confirmation, checks if the user has an organization.
  /// If not, redirects to the continue-onboarding flow.
  Future<void> _checkAndRedirectAfterConfirmation() async {
    try {
      final orgs = await _authService.loadUserOrganizations();
      if (!mounted) return;

      if (orgs.isEmpty) {
        Navigator.pushReplacement(
          context,
          createPlatformPageRoute(builder: (_) => const ContinueOnboardingPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          createOnboardingPageRoute(builder: (_) => const OfflineAwareOrgLoadingPage()),
        );
      }
    } catch (_) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          createPlatformPageRoute(builder: (_) => const LoginPage()),
        );
      }
    }
  }

  Future<void> _checkAuthState() async {
    final route = _authService.getInitialRoute();
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (route == '/login') {
        Navigator.pushReplacement(
          context,
          createPlatformPageRoute(builder: (_) => const LoginPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          createOnboardingPageRoute(builder: (_) => const OfflineAwareOrgLoadingPage()),
        );
      }
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WebMetaTags.setTitle('Posto POS');
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0.8, end: 1.0),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  return Transform.scale(scale: value, child: child);
                },
                child: Icon(Icons.store, size: 64, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              const Text(
                'Posto POS',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

extension AuthRoute on AuthService {
  String getInitialRoute() {
    if (!isAuthenticated) return '/login';
    return '/loading';
  }
}
