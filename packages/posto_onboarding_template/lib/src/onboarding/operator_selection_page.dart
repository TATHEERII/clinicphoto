import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posto_onboarding_template/src/core/onboarding_notifier.dart';
import 'package:posto_onboarding_template/src/core/localization/app_localization.dart';
import 'package:posto_onboarding_template/src/core/responsive_metrics.dart';
import 'package:posto_onboarding_template/src/services/auth_service.dart';
import 'package:posto_onboarding_template/src/services/secure_draft_storage.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';
import 'package:posto_onboarding_template/src/core/onboarding_result.dart';
import 'package:posto_onboarding_template/src/core/web_meta_tags.dart';
import 'package:posto_onboarding_template/src/widgets/adaptive_app_bar.dart';
import 'package:posto_onboarding_template/src/widgets/custom_button.dart';
import 'package:posto_onboarding_template/src/widgets/keyboard_actions.dart';
import 'package:posto_onboarding_template/src/utils/haptic_helper.dart';
import 'package:posto_onboarding_template/src/widgets/responsive_container.dart';
import 'package:posto_onboarding_template/src/widgets/step_indicator.dart';

class OperatorSelectionPage extends ConsumerStatefulWidget {
  const OperatorSelectionPage({super.key});

  @override
  ConsumerState<OperatorSelectionPage> createState() =>
      _OperatorSelectionPageState();
}

class _OperatorSelectionPageState extends ConsumerState<OperatorSelectionPage> {
  bool _isLoading = false;
  bool _isSolo = true;

  Future<void> _handleContinue() async {
    setState(() => _isLoading = true);

    try {
      final l10n = AppLocalizations.of(context);
      final notifier = ref.read(onboardingStateProvider.notifier);
      final state = ref.read(onboardingStateProvider);

      notifier.updateField(isSoloOperator: _isSolo);

      await AuthService().createOrganizationFromState(
        name: state.orgName,
        businessType: state.businessType,
        language: state.language,
      );

      SecureDraftStorage().clearDraft();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.get('welcome_org')} ${state.orgName}! ${l10n.get('workspace_ready')}',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      SecureDraftStorage().clearDraft();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.get('welcome_org')} ${state.orgName}! ${l10n.get('workspace_ready')}',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      final result = OnboardingResult(
        businessType: state.businessType,
        isMultiOperator: !_isSolo,
        language: state.language,
        selectedFeatures: const [],
        platform: PlatformDetector.current,
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          '/onboarding-complete',
          arguments: result,
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final l10n = AppLocalizations.of(context);

      AuthService().forceSignOut();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.get('error_prefix')} $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    WebMetaTags.setTitle('Posto POS - Operator Setup');
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final metrics = ResponsiveMetrics.of(context);

    final formContent = OnboardingKeyboardActions(
      onSubmit: _handleContinue,
      onBack: () => Navigator.pop(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepIndicator(
            currentStep: 2,
            totalSteps: 3,
            labels: [
              l10n.get('account_details'),
              l10n.get('business_type'),
              l10n.get('operator_setup'),
            ],
          ),
          const SizedBox(height: 20),
          _buildOperatorCard(
            context,
            icon: Icons.person,
            title: l10n.get('solo_operator'),
            description: l10n.get('solo_operator_desc'),
            isSelected: _isSolo,
            onTap: () {
              HapticHelper.selectionClick();
              setState(() => _isSolo = true);
            },
          ),
          const SizedBox(height: 12),
          _buildOperatorCard(
            context,
            icon: Icons.people,
            title: l10n.get('multi_operator'),
            description: l10n.get('multi_operator_desc'),
            isSelected: !_isSolo,
            onTap: () {
              HapticHelper.selectionClick();
              setState(() => _isSolo = false);
            },
          ),
          const SizedBox(height: 32),
          CustomButton(
            text: l10n.get('continue_setup'),
            isLoading: _isLoading,
            icon: Icons.arrow_forward,
            onPressed: _isLoading ? null : _handleContinue,
          ),
        ],
      ),
    );

    final illustrationContent = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.group, size: 80, color: theme.primaryColor),
        const SizedBox(height: 16),
        Text(
          l10n.get('operator_selection'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.get('operator_selection_subtitle'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AdaptiveAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: l10n.get('operator_selection'),
      ),
      body:
          metrics.useSideBySideLayout
              ? Row(
                children: [
                  Expanded(
                    flex: 45,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: illustrationContent,
                    ),
                  ),
                  const SizedBox(width: 48),
                  Expanded(
                    flex: 55,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(0, 32, 32, 32),
                      child: ResponsiveContainer(
                        padding: EdgeInsets.zero,
                        child: formContent,
                      ),
                    ),
                  ),
                ],
              )
              : SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ResponsiveContainer(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      illustrationContent,
                      const SizedBox(height: 24),
                      formContent,
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildOperatorCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? theme.primaryColor.withValues(alpha: 0.08)
                    : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? theme.primaryColor : Colors.grey.shade200,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      isSelected
                          ? theme.primaryColor.withValues(alpha: 0.1)
                          : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: isSelected ? theme.primaryColor : Colors.grey.shade600,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? theme.primaryColor : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isSelected ? theme.primaryColor : Colors.grey.shade300,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
