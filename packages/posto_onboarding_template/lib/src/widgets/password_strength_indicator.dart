import 'package:flutter/material.dart';
import '../core/password_strength.dart';

class PasswordStrengthIndicator extends StatefulWidget {
  final String password;
  final String locale;
  final bool showRequirements;
  final ValueChanged<PasswordStrengthResult>? onStrengthChanged;

  const PasswordStrengthIndicator({
    super.key,
    required this.password,
    this.locale = 'en',
    this.showRequirements = true,
    this.onStrengthChanged,
  });

  @override
  State<PasswordStrengthIndicator> createState() =>
      _PasswordStrengthIndicatorState();
}

class _PasswordStrengthIndicatorState extends State<PasswordStrengthIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  PasswordStrengthResult? _lastResult;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
    _calculateStrength();
  }

  @override
  void didUpdateWidget(PasswordStrengthIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.password != widget.password) {
      _calculateStrength();
    }
  }

  void _calculateStrength() {
    final result = PasswordStrengthCalculator.calculate(
      widget.password,
      locale: widget.locale,
    );
    if (_lastResult?.level != result.level) {
      _animationController.forward(from: 0);
    }
    _lastResult = result;
    // Don't call callback during build phase - it causes setState during build error
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onStrengthChanged?.call(result);
        }
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = PasswordStrengthCalculator.calculate(
      widget.password,
      locale: widget.locale,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStrengthMeter(result),
        const SizedBox(height: 8),
        _buildStrengthLabel(result),
        if (widget.showRequirements && widget.password.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildRequirementsList(result),
        ],
      ],
    );
  }

  Widget _buildStrengthMeter(PasswordStrengthResult result) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          height: 6,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            widthFactor: (result.score / 100) * _animation.value,
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [result.color, result.color.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStrengthLabel(PasswordStrengthResult result) {
    if (widget.password.isEmpty) return const SizedBox.shrink();
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Row(
        key: ValueKey(result.level),
        children: [
          Icon(_getStrengthIcon(result.level), size: 16, color: result.color),
          const SizedBox(width: 6),
          Text(
            result.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: result.color,
            ),
          ),
          const Spacer(),
          Text(
            '${result.score.toInt()}%',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  IconData _getStrengthIcon(PasswordStrength level) {
    switch (level) {
      case PasswordStrength.veryWeak:
      case PasswordStrength.weak:
        return Icons.warning_rounded;
      case PasswordStrength.fair:
        return Icons.info_outline_rounded;
      case PasswordStrength.good:
      case PasswordStrength.strong:
      case PasswordStrength.veryStrong:
        return Icons.check_circle_outline_rounded;
    }
  }

  Widget _buildRequirementsList(PasswordStrengthResult result) {
    final reqs = [
      ('min_length', '8+ chars'),
      ('uppercase', 'A-Z'),
      ('lowercase', 'a-z'),
      ('number', '0-9'),
      ('special', '!@#\$'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children:
          reqs.map((req) {
            final isMet = result.metRequirements.contains(req.$1);
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isMet ? Color(0xFFD1FAE5) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isMet ? Color(0xFF10B981) : Colors.grey.shade300,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isMet ? Icons.check_rounded : Icons.circle_outlined,
                    size: 14,
                    color: isMet ? Color(0xFF10B981) : Colors.grey.shade500,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    req.$2,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isMet ? FontWeight.w600 : FontWeight.normal,
                      color: isMet ? Color(0xFF10B981) : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }
}
