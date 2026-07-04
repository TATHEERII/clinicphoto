import 'package:flutter/material.dart';
import '../core/animated_button.dart';
import '../core/app_theme.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final bool isLoading;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isSecondary;

  const CustomButton({
    super.key,
    required this.text,
    this.isLoading = false,
    this.icon,
    this.onPressed,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonChild =
        isLoading
            ? SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isSecondary ? AppColors.primary : Colors.white,
                ),
              ),
            )
            : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(text),
              ],
            );

    if (isSecondary) {
      return AnimatedButton(
        onPressed: isLoading ? null : onPressed,
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: buttonChild),
        ),
      );
    }

    return AnimatedButton(
      onPressed: isLoading ? null : onPressed,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: DefaultTextStyle(
            style: const TextStyle(color: Colors.white),
            child: buttonChild,
          ),
        ),
      ),
    );
  }
}
