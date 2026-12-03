import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/auth_gate.dart';
import '../auth/continue_onboarding_page.dart';
import '../auth/email_confirmed_page.dart';
import '../auth/login_page.dart';
import '../auth/org_select_page.dart';
import '../auth/reset_password_page.dart';
import '../auth/offline_aware_org_loading_page.dart';
import '../auth/suspended_tenant_page.dart';
import '../dashboard/dashboard_page.dart';
import '../onboarding/onboarding_account_page.dart';
import '../onboarding/onboarding_complete_page.dart';
import '../widgets/patient_history_page.dart';
import '../services/auth_service.dart';
import '../services/locale_state.dart';
import '../services/connectivity_service.dart';
import 'feature_registry.dart';
import 'localization/app_localization.dart';
import 'app_theme.dart';

import '../modules/business_module_template.dart';
import '../modules/business_pack.dart';
import '../modules/module_registry.dart';

import 'package:posto_onboarding_template/src/core/onboarding_result.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';
import 'package:posto_onboarding_template/src/core/web_meta_tags.dart';

/// Pre-built onboarding + dashboard shell.
///
/// Initializes [ConnectivityService] automatically. Routes [dashboard]
/// to [DashboardPage] which has built-in online/offline awareness.
///
/// If your app uses Riverpod, wrap [PostoOnboardingTemplate] in a
/// [ProviderScope] at the widget-tree level so that
/// [OnboardingCompleteCallback] and any Riverpod providers used by
/// child pages have a scope.
typedef OnboardingCompleteCallback = void Function(OnboardingResult result);

class PostoOnboardingTemplate extends StatelessWidget {
  final List<BusinessModuleTemplate> modules;
  final List<BusinessPack> packs;
  final bool showCoreDashboardCards;
  final Widget Function(BuildContext, String)? emptyStateBuilder;
  final LocaleState localeState;
  final RouteFactory? onGenerateRoute;
  final OnboardingCompleteCallback? onOnboardingComplete;
  final String termsUrl;

  const PostoOnboardingTemplate({
    super.key,
    required this.modules,
    this.packs = const [],
    this.showCoreDashboardCards = false,
    this.emptyStateBuilder,
    required this.localeState,
    this.onGenerateRoute,
    this.onOnboardingComplete,
    this.termsUrl = '',
  });

  ModuleRegistry get _moduleRegistry =>
      ModuleRegistry(templates: modules, packs: packs);

  static OnboardingCompleteCallback? of(BuildContext context) {
    final widget =
        context
            .dependOnInheritedWidgetOfExactType<_InheritedOnboardingTemplate>();
    return widget?.data.onOnboardingComplete;
  }

  static String? termsUrlOf(BuildContext context) {
    final widget =
        context
            .dependOnInheritedWidgetOfExactType<_InheritedOnboardingTemplate>();
    final url = widget?.data.termsUrl;
    if (url == null || url.isEmpty) return null;
    return url;
  }

  Map<String, WidgetBuilder> buildRoutes() {
    return {
      '/': (context) => const AuthGate(),
      '/login': (context) => const LoginPage(),
      '/signup': (context) => const OnboardingAccountPage(),
      '/loading': (context) => const OfflineAwareOrgLoadingPage(),
      '/org-select': (context) => const OrgSelectPage(),
      '/reset-password': (context) => const ResetPasswordPage(),
      '/email-confirmed': (context) {
        final email =
            ModalRoute.of(context)?.settings.arguments as String? ?? '';
        return EmailConfirmedPage(email: email);
      },
      '/continue-onboarding': (context) => const ContinueOnboardingPage(),
      '/onboarding-complete': (context) {
        final result =
            ModalRoute.of(context)?.settings.arguments as OnboardingResult? ??
            OnboardingResult(
              businessType: '',
              isMultiOperator: false,
              language: 'en',
              selectedFeatures: [],
              platform: AppPlatform.mobile,
            );
        return _OnboardingCompleteWrapper(result: result);
      },
      '/dashboard':
          (context) => _SuspensionAwareDashboardWrapper(
            child: DashboardPage(
              moduleRegistry: _moduleRegistry,
              showCoreDashboardCards: showCoreDashboardCards,
              emptyStateBuilder: emptyStateBuilder,
            ),
          ),
      '/clinic/patient-history':
          (context) => const PatientHistoryPage(),
    };
  }

  void registerFeatureRegistry() {
    FeatureRegistry().initialize();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedOnboardingTemplate(
      data: this,
      child: ListenableBuilder(
        listenable: localeState,
        builder: (context, _) {
          final isUrdu = localeState.locale.languageCode == 'ur';
          return MaterialApp(
            title: 'Posto POS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(
              context,
              fontFamily: isUrdu ? 'NotoNastaliqUrdu' : null,
            ),
            locale: localeState.locale,
            supportedLocales: const [Locale('en'), Locale('ur')],
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routes: buildRoutes(),
            onGenerateRoute: onGenerateRoute,
            builder: (context, child) {
              if (child == null) return const SizedBox.shrink();
              final route = ModalRoute.of(context);
              final name = route?.settings.name;
              // Only intercept back navigation for in-progress onboarding
              // routes. Login, signup and dashboard keep normal back behavior.
              final interceptBack =
                  name != '/login' && name != '/signup' && name != '/dashboard';
              WebMetaTags.setThemeColor('#2563EB');
              return PopScope(
                canPop: !interceptBack,
                onPopInvokedWithResult: (didPop, result) {
                  if (didPop) return;
                  if (interceptBack) {
                    Navigator.of(context).pushReplacementNamed('/dashboard');
                  }
                },
                child: child,
              );
            },
          );
        },
      ),
    );
  }
}

class _InheritedOnboardingTemplate extends InheritedWidget {
  final PostoOnboardingTemplate data;

  const _InheritedOnboardingTemplate({
    required this.data,
    required super.child,
  });

  @override
  bool updateShouldNotify(_InheritedOnboardingTemplate old) => false;
}

class _OnboardingCompleteWrapper extends StatelessWidget {
  final OnboardingResult result;

  const _OnboardingCompleteWrapper({required this.result});

  @override
  Widget build(BuildContext context) {
    final callback = PostoOnboardingTemplate.of(context);
    return OnboardingCompletePage(result: result, onComplete: callback);
  }
}

/// Wraps the [DashboardPage] with a suspension check so that every
/// navigation to the dashboard (including from org-select, refresh,
/// or deep links) verifies the tenant isn't suspended.
///
/// If suspended, the dashboard is replaced with [_SuspendedTenantPage].
class _SuspensionAwareDashboardWrapper extends StatefulWidget {
  final Widget child;

  const _SuspensionAwareDashboardWrapper({required this.child});

  @override
  State<_SuspensionAwareDashboardWrapper> createState() =>
      _SuspensionAwareDashboardWrapperState();
}

class _SuspensionAwareDashboardWrapperState
    extends State<_SuspensionAwareDashboardWrapper> {
  final _authService = AuthService();
  bool _checking = true;
  bool _suspended = false;

  @override
  void initState() {
    super.initState();
    _verifySuspension();
  }

  Future<void> _verifySuspension() async {
    final orgId = _authService.currentOrganizationId;
    if (orgId == null) {
      if (mounted) setState(() => _checking = false);
      return;
    }

    try {
      final response = await Supabase.instance.client
          .from('tenant_plans')
          .select('status')
          .eq('organization_id', orgId)
          .eq('status', 'suspended')
          .limit(1);

      final list = response as List;
      if (mounted) {
        setState(() {
          _suspended = list.isNotEmpty;
          _checking = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _handleSignOut() async {
    try {
      await _authService.signOut();
    } catch (_) {
      // Network sign out failed. Use forceSignOut to set the local
      // _forceSignedOut flag so AuthService.isAuthenticated returns false.
      // Otherwise LoginPage.initState will detect the stale session and
      // redirect back to /loading -> suspension check -> infinite loop.
      _authService.forceSignOut();
    }
    if (!mounted) return;
    // Wipe the entire navigation stack and land on a fresh login page.
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_suspended) {
      return SuspendedTenantPage(
        organizationId: _authService.currentOrganizationId ?? '',
        onSignOut: _handleSignOut,
      );
    }

    return widget.child;
  }
}
