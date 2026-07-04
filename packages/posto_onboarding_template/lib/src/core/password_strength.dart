import 'package:flutter/material.dart';

/// Password strength levels
enum PasswordStrength { veryWeak, weak, fair, good, strong, veryStrong }

/// Password strength result
class PasswordStrengthResult {
  final PasswordStrength level;
  final double score;
  final String label;
  final Color color;
  final List<String> requirements;
  final List<String> metRequirements;

  const PasswordStrengthResult({
    required this.level,
    required this.score,
    required this.label,
    required this.color,
    this.requirements = const [],
    this.metRequirements = const [],
  });

  bool get isStrongEnough => level.index >= PasswordStrength.good.index;
}

/// Password strength calculator
class PasswordStrengthCalculator {
  static const _commonPasswords = [
    'password',
    '123456',
    '12345678',
    'qwerty',
    'abc123',
    'password123',
    'admin',
    'letmein',
    'welcome',
    'monkey',
  ];

  static PasswordStrengthResult calculate(
    String password, {
    String locale = 'en',
  }) {
    if (password.isEmpty) {
      return PasswordStrengthResult(
        level: PasswordStrength.veryWeak,
        score: 0,
        label: _getLabel(PasswordStrength.veryWeak, locale),
        color: _getColor(PasswordStrength.veryWeak),
        requirements: _getRequirements(locale),
        metRequirements: [],
      );
    }

    double score = 0;
    List<String> metRequirements = [];

    if (password.length >= 8) {
      score += 20;
      metRequirements.add('min_length');
    }
    if (password.length >= 12) {
      score += 10;
      metRequirements.add('recommended_length');
    }
    if (password.contains(RegExp(r'[A-Z]'))) {
      score += 15;
      metRequirements.add('uppercase');
    }
    if (password.contains(RegExp(r'[a-z]'))) {
      score += 15;
      metRequirements.add('lowercase');
    }
    if (password.contains(RegExp(r'[0-9]'))) {
      score += 15;
      metRequirements.add('number');
    }
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      score += 15;
      metRequirements.add('special');
    }

    int charTypes = 0;
    if (password.contains(RegExp(r'[A-Z]'))) charTypes++;
    if (password.contains(RegExp(r'[a-z]'))) charTypes++;
    if (password.contains(RegExp(r'[0-9]'))) charTypes++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) charTypes++;
    if (charTypes >= 3) score += 5;
    if (charTypes >= 4) score += 5;

    if (_commonPasswords.contains(password.toLowerCase())) {
      score = score * 0.3;
    }

    if (RegExp(r'(.)\1{2,}').hasMatch(password)) {
      score = score * 0.8;
    }

    score = score.clamp(0, 100);

    PasswordStrength level;
    if (score < 20) {
      level = PasswordStrength.veryWeak;
    } else if (score < 40) {
      level = PasswordStrength.weak;
    } else if (score < 60) {
      level = PasswordStrength.fair;
    } else if (score < 80) {
      level = PasswordStrength.good;
    } else if (score < 90) {
      level = PasswordStrength.strong;
    } else {
      level = PasswordStrength.veryStrong;
    }

    return PasswordStrengthResult(
      level: level,
      score: score,
      label: _getLabel(level, locale),
      color: _getColor(level),
      requirements: _getRequirements(locale),
      metRequirements: metRequirements,
    );
  }

  static Color _getColor(PasswordStrength level) {
    switch (level) {
      case PasswordStrength.veryWeak:
        return const Color(0xFFEF4444);
      case PasswordStrength.weak:
        return const Color(0xFFF97316);
      case PasswordStrength.fair:
        return const Color(0xFFEAB308);
      case PasswordStrength.good:
        return const Color(0xFF84CC16);
      case PasswordStrength.strong:
        return const Color(0xFF22C55E);
      case PasswordStrength.veryStrong:
        return const Color(0xFF10B981);
    }
  }

  static String _getLabel(PasswordStrength level, String locale) {
    if (locale == 'ur') {
      switch (level) {
        case PasswordStrength.veryWeak:
          return 'بہت کمزور';
        case PasswordStrength.weak:
          return 'کمزور';
        case PasswordStrength.fair:
          return 'مناسب';
        case PasswordStrength.good:
          return 'اچھا';
        case PasswordStrength.strong:
          return 'مضبوط';
        case PasswordStrength.veryStrong:
          return 'بہت مضبوط';
      }
    }
    switch (level) {
      case PasswordStrength.veryWeak:
        return 'Very Weak';
      case PasswordStrength.weak:
        return 'Weak';
      case PasswordStrength.fair:
        return 'Fair';
      case PasswordStrength.good:
        return 'Good';
      case PasswordStrength.strong:
        return 'Strong';
      case PasswordStrength.veryStrong:
        return 'Very Strong';
    }
  }

  static List<String> _getRequirements(String locale) {
    return [
      'min_length',
      'recommended_length',
      'uppercase',
      'lowercase',
      'number',
      'special',
    ];
  }
}
