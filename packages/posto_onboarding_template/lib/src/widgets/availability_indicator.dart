import 'package:flutter/material.dart';

class AvailabilityIndicator extends StatelessWidget {
  final bool isChecking;
  final bool isAvailable;
  final bool hasContent;
  final String? error;
  final String availableText;
  final String unavailableText;
  final String checkingText;
  final String errorText;

  const AvailabilityIndicator({
    super.key,
    required this.isChecking,
    required this.isAvailable,
    this.hasContent = false,
    this.error,
    this.availableText = 'Available',
    this.unavailableText = 'Already in use',
    this.checkingText = 'Checking...',
    this.errorText = 'Verify on create',
  });

  @override
  Widget build(BuildContext context) {
    if (!hasContent) return const SizedBox.shrink();
    if (error != null) {
      return _buildPill(errorText, Colors.orange);
    }
    if (isChecking) {
      return _buildPill(checkingText, Colors.grey);
    }
    if (!isAvailable) {
      return _buildPill(unavailableText, Colors.red);
    }
    return _buildPill(availableText, Colors.green);
  }

  Widget _buildPill(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isChecking)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 1.5, color: color),
            )
          else if (error != null)
            Icon(Icons.warning_rounded, size: 12, color: color)
          else if (!isAvailable)
            Icon(Icons.close, size: 12, color: color)
          else
            Icon(Icons.check, size: 12, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}
