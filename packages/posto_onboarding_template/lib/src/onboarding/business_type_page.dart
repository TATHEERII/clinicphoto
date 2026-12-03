import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posto_onboarding_template/src/core/onboarding_notifier.dart';
import 'package:posto_onboarding_template/src/core/onboarding_step.dart';
import 'package:posto_onboarding_template/src/core/localization/app_localization.dart';
import 'package:posto_onboarding_template/src/core/responsive_metrics.dart';
import 'package:posto_onboarding_template/src/core/platform_page_route.dart';
import 'package:posto_onboarding_template/src/core/web_meta_tags.dart';
import 'package:posto_onboarding_template/src/modules/business_module_template.dart';
import 'package:posto_onboarding_template/src/onboarding/operator_selection_page.dart';
import 'package:posto_onboarding_template/src/utils/haptic_helper.dart';
import 'package:posto_onboarding_template/src/widgets/adaptive_app_bar.dart';
import 'package:posto_onboarding_template/src/widgets/custom_button.dart';
import 'package:posto_onboarding_template/src/widgets/keyboard_actions.dart';
import 'package:posto_onboarding_template/src/widgets/responsive_container.dart';
import 'package:posto_onboarding_template/src/widgets/step_indicator.dart';
import 'package:posto_onboarding_template/src/widgets/platform_card.dart';

class BusinessTypePage extends ConsumerStatefulWidget {
  const BusinessTypePage({super.key});

  @override
  ConsumerState<BusinessTypePage> createState() => _BusinessTypePageState();
}

class _BusinessTypePageState extends ConsumerState<BusinessTypePage> {
  String? _selectedType;

  @override
  Widget build(BuildContext context) {
    WebMetaTags.setTitle('Posto POS - Select Module');
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final modules = DefaultBusinessModules.all();
    final metrics = ResponsiveMetrics.of(context);
    final notifier = ref.read(onboardingStateProvider.notifier);

    final illustrationContent = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.store, size: 80, color: theme.primaryColor),
        const SizedBox(height: 20),
        Text(
          l10n.get('select_module'),
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.get('select_module_subtitle'),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );

    if (metrics.useSideBySideLayout) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AdaptiveAppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: l10n.get('module_selection'),
        ),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: _buildDesktopLayout(modules, l10n, notifier),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AdaptiveAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: l10n.get('module_selection'),
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: ResponsiveContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              illustrationContent,
              const SizedBox(height: 24),
              _buildMobileLayout(modules, l10n, notifier),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(
    List<BusinessModuleTemplate> modules,
    AppLocalizations l10n,
    OnboardingNotifier notifier,
  ) {
    return OnboardingKeyboardActions(
      onSubmit: () => _handleContinue(context, notifier),
      onBack: () => Navigator.pop(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepIndicator(
            currentStep: 1,
            totalSteps: 3,
            labels: [
              l10n.get('account_details'),
              l10n.get('business_type'),
              l10n.get('operator_setup'),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children:
                modules.map((m) => _buildGridModuleCard(m, l10n)).toList(),
          ),
          const SizedBox(height: 20),
          CustomButton(
            text: l10n.get('continue_setup'),
            isLoading: false,
            icon: Icons.arrow_forward,
            onPressed: () => _handleContinue(context, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(
    List<BusinessModuleTemplate> modules,
    AppLocalizations l10n,
    OnboardingNotifier notifier,
  ) {
    return OnboardingKeyboardActions(
      onSubmit: () => _handleContinue(context, notifier),
      onBack: () => Navigator.pop(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepIndicator(
            currentStep: 1,
            totalSteps: 3,
            labels: [
              l10n.get('account_details'),
              l10n.get('business_type'),
              l10n.get('operator_setup'),
            ],
          ),
          const SizedBox(height: 20),
          ...modules.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildModuleCard(m, l10n),
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            text: l10n.get('continue_setup'),
            isLoading: false,
            icon: Icons.arrow_forward,
            onPressed: () => _handleContinue(context, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BusinessModuleTemplate module,
    AppLocalizations l10n,
  ) {
    final isSelected = _selectedType == module.id;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: PlatformCard(
        onTap: () {
          HapticHelper.selectionClick();
          setState(() => _selectedType = module.id);
        },
        selected: isSelected,
        borderRadius: BorderRadius.circular(16),
        padding: EdgeInsets.zero,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 48,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      isSelected
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : Colors.grey.shade50,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(16),
                  ),
                ),
                child: Icon(
                  module.icon,
                  size: 24,
                  color: isSelected ? AppColors.primary : Colors.grey.shade600,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.get(module.id),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color:
                              isSelected
                                  ? AppColors.primary
                                  : AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.get('${module.id}_desc'),
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              isSelected
                                  ? AppColors.primary.withValues(alpha: 0.7)
                                  : AppColors.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              if (isSelected)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.check_circle,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridModuleCard(
    BusinessModuleTemplate module,
    AppLocalizations l10n,
  ) {
    final isSelected = _selectedType == module.id;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: SizedBox(
        width: 280,
        child: PlatformCard(
          onTap: () {
            HapticHelper.selectionClick();
            setState(() => _selectedType = module.id);
          },
          selected: isSelected,
          borderRadius: BorderRadius.circular(16),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      module.icon,
                      size: 24,
                      color:
                          isSelected ? AppColors.primary : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.get(module.id),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color:
                            isSelected
                                ? AppColors.primary
                                : AppColors.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                      size: 20,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.get('${module.id}_desc'),
                style: TextStyle(
                  fontSize: 12,
                  color:
                      isSelected
                          ? AppColors.primary.withValues(alpha: 0.7)
                          : AppColors.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleContinue(BuildContext context, OnboardingNotifier notifier) {
    if (_selectedType == null) {
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.get('select_module')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    notifier.updateField(businessType: _selectedType!);
    notifier.goToStep(OnboardingStep.operatorSetup);

    Navigator.pushReplacement(
      context,
      createPlatformPageRoute(builder: (_) => const OperatorSelectionPage()),
    );
  }
}
