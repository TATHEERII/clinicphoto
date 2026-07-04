import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';

class StepIndicator extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String> labels;

  const StepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = PlatformDetector.isDesktop;

    final circleSize = isDesktop ? 36.0 : 28.0;
    final iconSize = isDesktop ? 18.0 : 16.0;
    final numberFontSize = isDesktop ? 14.0 : 12.0;
    final labelFontSize = isDesktop ? 13.0 : 11.0;
    final verticalSpacing = isDesktop ? 8.0 : 4.0;
    final horizontalPadding = isDesktop ? 32.0 : 24.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: isDesktop ? 24 : 16,
      ),
      child: Row(
        children: List.generate(totalSteps * 2 - 1, (index) {
          if (index.isOdd) {
            final stepIndex = index ~/ 2;
            final isCompleted = currentStep > stepIndex;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                height: isDesktop ? 3 : 2,
                color: isCompleted ? theme.primaryColor : Colors.grey.shade300,
              ),
            );
          }
          final stepIndex = index ~/ 2;
          final isActive = currentStep == stepIndex;
          final isCompleted = currentStep > stepIndex;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      isCompleted
                          ? theme.primaryColor
                          : isActive
                          ? theme.primaryColor.withValues(alpha: 0.15)
                          : Colors.grey.shade200,
                  border: Border.all(
                    color:
                        isCompleted || isActive
                            ? theme.primaryColor
                            : Colors.grey.shade300,
                    width: isDesktop ? 3 : 2,
                  ),
                ),
                child: Center(
                  child:
                      isCompleted
                          ? Icon(
                            Icons.check,
                            size: iconSize,
                            color: Colors.white,
                          )
                          : Text(
                            '${stepIndex + 1}',
                            style: TextStyle(
                              fontSize: numberFontSize,
                              fontWeight: FontWeight.bold,
                              color:
                                  isActive
                                      ? theme.primaryColor
                                      : Colors.grey.shade600,
                            ),
                          ),
                ),
              ),
              SizedBox(height: verticalSpacing),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: labelFontSize,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  color: isActive ? theme.primaryColor : Colors.grey.shade500,
                ),
                child: Text(labels[stepIndex]),
              ),
            ],
          );
        }),
      ),
    );
  }
}
