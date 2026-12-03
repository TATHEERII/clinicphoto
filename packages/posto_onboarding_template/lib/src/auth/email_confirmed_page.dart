import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/localization/app_localization.dart';
import '../core/responsive_metrics.dart';
import '../assets/onboarding_illustrations.dart';
import '../widgets/custom_button.dart';
import '../widgets/adaptive_app_bar.dart';
import '../widgets/responsive_container.dart';

/// Shown after a user clicks the email confirmation link.
/// Allows them to continue the onboarding flow.
class EmailConfirmedPage extends StatelessWidget {
  final String email;

  const EmailConfirmedPage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final metrics = ResponsiveMetrics.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pushReplacementNamed(context, '/login');
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AdaptiveAppBar(
            title: l10n.get('email_confirmed_title'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed:
                  () => Navigator.pushReplacementNamed(context, '/login'),
            ),
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              padding: EdgeInsets.symmetric(
                horizontal: metrics.horizontalPadding,
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OnboardingIllustrations.getEmailConfirmedIllustration(
                          size: 100,
                        ),
                        const SizedBox(height: 24),
                      Text(
                        l10n.get('email_confirmed_title'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.get('email_confirmed_subtitle'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              color: Colors.green.shade700,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                email,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      CustomButton(
                        text: l10n.get('continue_setup'),
                        isLoading: false,
                        icon: Icons.arrow_forward,
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                            context,
                            '/continue-onboarding',
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed:
                            () => Navigator.pushReplacementNamed(
                              context,
                              '/login',
                            ),
                        child: Text(l10n.get('back_to_login')),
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
}
