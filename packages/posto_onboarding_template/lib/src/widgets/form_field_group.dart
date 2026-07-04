import 'package:flutter/material.dart';

class FormFieldGroup extends StatelessWidget {
  final String label;
  final Color? color;
  final double fontSize;
  final double dividerThickness;
  final double spacing;

  const FormFieldGroup({
    super.key,
    required this.label,
    this.color,
    this.fontSize = 13,
    this.dividerThickness = 1,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Colors.grey.shade400;
    return Row(
      children: [
        Expanded(
          child: Divider(thickness: dividerThickness, color: effectiveColor),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: Text(
            label,
            style: TextStyle(fontSize: fontSize, color: effectiveColor),
          ),
        ),
        Expanded(
          child: Divider(thickness: dividerThickness, color: effectiveColor),
        ),
      ],
    );
  }
}
