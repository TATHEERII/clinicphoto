import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/services/locale_state.dart';
import 'package:posto_onboarding_template/src/core/onboarding_notifier.dart';
import 'package:posto_onboarding_template/src/utils/haptic_helper.dart';
import 'package:posto_onboarding_template/src/widgets/adaptive_app_bar.dart';
import 'package:posto_onboarding_template/src/widgets/side_by_side_layout.dart';
import 'package:posto_onboarding_template/src/widgets/responsive_container.dart';
import 'package:posto_onboarding_template/src/assets/onboarding_illustrations.dart';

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
              left: OnboardingIllustrations.getAuthIllustration(
                size: 120,
                color: theme.primaryColor,
              ),
              right: FocusTraversalGroup(
                child: Column(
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
      ),
    );
  }

  Future<void> _selectLanguage(
    BuildContext context,
    String languageCode,
  ) async {
    HapticHelper.lightImpact();
    await LocaleState().setLocale(Locale(languageCode));
    OnboardingNotifier.instance.updateField(language: languageCode);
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
    return Semantics(
      button: true,
      label: 'Select $title language',
      child: Card(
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
      ),
    );
  }
}
