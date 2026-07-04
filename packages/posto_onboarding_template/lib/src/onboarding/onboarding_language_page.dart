import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/services/locale_state.dart';
import 'package:posto_onboarding_template/src/utils/haptic_helper.dart';
import 'package:posto_onboarding_template/src/widgets/adaptive_app_bar.dart';
import 'package:posto_onboarding_template/src/widgets/side_by_side_layout.dart';
import 'package:posto_onboarding_template/src/widgets/responsive_container.dart';

class OnboardingLanguagePage extends StatelessWidget {
  final bool isFirstLaunch;
  final ValueChanged<String>? onComplete;

  const OnboardingLanguagePage({
    super.key,
    this.isFirstLaunch = false,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AdaptiveAppBar(
        title: isFirstLaunch ? 'Welcome' : 'Select Language',
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          child: SingleChildScrollView(
            child: SideBySideLayout(
              left: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.language, size: 64, color: theme.primaryColor),
                  const SizedBox(height: 16),
                  Text(
                    isFirstLaunch ? 'Welcome to Posto POS' : 'Select Language',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isFirstLaunch
                        ? 'Please select your preferred language to continue'
                        : 'Choose your preferred language',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
              right: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  _LanguageOption(
                    title: 'English',
                    subtitle: 'English',
                    icon: Icons.translate,
                    onTap: () => _selectLanguage(context, 'en'),
                  ),
                  const SizedBox(height: 16),
                  _LanguageOption(
                    title: 'Urdu',
                    subtitle: 'اردو',
                    icon: Icons.translate,
                    onTap: () => _selectLanguage(context, 'ur'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _selectLanguage(BuildContext context, String languageCode) {
    HapticHelper.lightImpact();
    LocaleState().setLocale(Locale(languageCode));
    if (!context.mounted) return;

    if (isFirstLaunch) {
      Navigator.pushReplacementNamed(context, '/login');
    } else if (onComplete != null) {
      onComplete!(languageCode);
    }
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 40, color: theme.primaryColor),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: theme.primaryColor),
            ],
          ),
        ),
      ),
    );
  }
}
