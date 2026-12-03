import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/onboarding_step.dart';

class OnboardingIllustrations {
  static Widget getIllustration(
    OnboardingStep step, {
    double size = 80,
    Color? color,
  }) {
    final effectiveColor = color ?? const Color(0xFF2563EB);
    final iconData = _getIcon(step);
    final label = _getLabel(step);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: effectiveColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(iconData, size: size * 0.5, color: effectiveColor),
        ),
        if (label != null) ...[
          const SizedBox(height: 16),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: size * 0.2,
              fontWeight: FontWeight.bold,
              color: effectiveColor,
            ),
          ),
        ],
      ],
    );
  }

  static Widget getAuthIllustration({
    double size = 80,
    Color? color,
  }) {
    final effectiveColor = color ?? const Color(0xFF2563EB);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: effectiveColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.store,
            size: size * 0.5,
            color: effectiveColor,
          ),
        ),
      ],
    );
  }

  static Widget getEmailConfirmedIllustration({
    double size = 80,
    Color? color,
  }) {
    final effectiveColor = color ?? Colors.green;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: effectiveColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.verified_outlined,
            size: size * 0.5,
            color: effectiveColor,
          ),
        ),
      ],
    );
  }

  static IconData _getIcon(OnboardingStep step) {
    switch (step) {
      case OnboardingStep.language:
        return Icons.language;
      case OnboardingStep.accountDetails:
        return Icons.person_outline;
      case OnboardingStep.businessType:
        return Icons.store;
      case OnboardingStep.operatorSetup:
        return Icons.group;
      case OnboardingStep.complete:
        return Icons.check_circle;
    }
  }

  static String? _getLabel(OnboardingStep step) {
    switch (step) {
      case OnboardingStep.language:
        return null;
      case OnboardingStep.accountDetails:
        return null;
      case OnboardingStep.businessType:
        return null;
      case OnboardingStep.operatorSetup:
        return null;
      case OnboardingStep.complete:
        return null;
    }
  }
}
