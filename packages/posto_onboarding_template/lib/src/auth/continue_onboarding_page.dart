import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posto_onboarding_template/src/core/onboarding_notifier.dart';
import 'package:posto_onboarding_template/src/core/onboarding_state.dart';
import 'package:posto_onboarding_template/src/core/onboarding_step.dart';
import 'package:posto_onboarding_template/src/core/responsive_metrics.dart';
import 'package:posto_onboarding_template/src/services/auth_service.dart';
import 'package:posto_onboarding_template/src/services/secure_draft_storage.dart';
import 'package:posto_onboarding_template/src/core/localization/app_localization.dart';
import 'package:posto_onboarding_template/src/onboarding/business_type_page.dart';
import 'package:posto_onboarding_template/src/widgets/adaptive_app_bar.dart';
import 'package:posto_onboarding_template/src/widgets/custom_button.dart';
import 'package:posto_onboarding_template/src/widgets/responsive_container.dart';
import 'package:posto_onboarding_template/src/core/platform_page_route.dart';
import 'package:posto_onboarding_template/src/assets/onboarding_illustrations.dart';

class ContinueOnboardingPage extends ConsumerWidget {
  const ContinueOnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final metrics = ResponsiveMetrics.of(context);
    final notifier = ref.read(onboardingStateProvider.notifier);
    final state = ref.watch(onboardingStateProvider);
    final hasDraft = state.orgName.isNotEmpty || state.email.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _goToLogin(context, notifier);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AdaptiveAppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => _goToLogin(context, notifier),
            ),
            title: l10n.get('continue_setup_title'),
          ),
          body: Center(
            child: SingleChildScrollView(
              child: ResponsiveContainer(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.horizontalPadding,
                ),
                child: FocusTraversalGroup(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OnboardingIllustrations.getAuthIllustration(
                          size: 100,
                          color: hasDraft ? theme.primaryColor : Colors.orange,
                        ),
                        const SizedBox(height: 24),
                      Text(
                        hasDraft
                            ? l10n.get('continue_setup_title')
                            : l10n.get('no_draft_title'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color:
                              hasDraft
                                  ? theme.primaryColor
                                  : Colors.orange.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        hasDraft
                            ? l10n.get('continue_setup_subtitle')
                            : l10n.get('no_draft_subtitle'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (hasDraft) ...[
                        CustomButton(
                          text: l10n.get('continue_setup'),
                          isLoading: false,
                          icon: Icons.arrow_forward,
                          onPressed: () => _continueSetup(context, notifier, state),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/signup');
                        },
                        child: Text(l10n.get('start_fresh')),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _continueSetup(BuildContext context, OnboardingNotifier notifier, OnboardingState state) async {
    final authService = AuthService();

    if (authService.currentUser == null) {
      // Resume the saved draft rather than starting over. The account page
      // repopulates its fields from the notifier state.
      await notifier.restoreDraft();
      notifier.goToStep(OnboardingStep.accountDetails);
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context, '/signup');
      return;
    }

    notifier.goToStep(OnboardingStep.businessType);
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      createPlatformPageRoute(builder: (_) => const BusinessTypePage()),
    );
  }

  void _goToLogin(BuildContext context, OnboardingNotifier notifier) {
    SecureDraftStorage().clearDraft();
    notifier.reset();
    Navigator.pushReplacementNamed(context, '/login');
  }
}
