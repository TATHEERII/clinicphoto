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

    final circleSize = isDesktop ? 40.0 : 28.0;
    final iconSize = isDesktop ? 20.0 : 16.0;
    final numberFontSize = isDesktop ? 16.0 : 12.0;
    final labelFontSize = isDesktop ? 14.0 : 11.0;
    final labelFontWeight = isDesktop ? FontWeight.w600 : FontWeight.normal;
    final verticalSpacing = isDesktop ? 12.0 : 4.0;
    final horizontalPadding = isDesktop ? 40.0 : 24.0;
    final outerVerticalPadding = isDesktop ? 32.0 : 16.0;
    final connectorHeight = isDesktop ? 3.0 : 2.0;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: outerVerticalPadding,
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
                height: connectorHeight,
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
                  fontWeight: labelFontWeight,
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
