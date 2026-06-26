import 'package:flutter/material.dart';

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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: List.generate(totalSteps * 2 - 1, (index) {
          if (index.isOdd) {
            // Connector line
            final stepIndex = index ~/ 2;
            final isCompleted = currentStep > stepIndex;
            return Expanded(
              child: Container(
                height: 2,
                color: isCompleted ? theme.primaryColor : Colors.grey.shade300,
              ),
            );
          }
          // Step circle + label
          final stepIndex = index ~/ 2;
          final isActive = currentStep == stepIndex;
          final isCompleted = currentStep > stepIndex;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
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
                    width: 2,
                  ),
                ),
                child: Center(
                  child:
                      isCompleted
                          ? Icon(Icons.check, size: 16, color: Colors.white)
                          : Text(
                            '${stepIndex + 1}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color:
                                  isActive
                                      ? theme.primaryColor
                                      : Colors.grey.shade600,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                labels[stepIndex],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                  color: isActive ? theme.primaryColor : Colors.grey.shade500,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
