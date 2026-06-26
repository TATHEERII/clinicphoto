import 'dart:core';

class AppValidators {
  static final RegExp emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

  static bool isValidEmail(String email) => emailRegex.hasMatch(email.trim());

  static String? validateEmail(String? value, String Function(String) getText) {
    if (value == null || value.trim().isEmpty) {
      return getText('email_required');
    }
    if (!isValidEmail(value)) {
      return getText('email_invalid');
    }
    return null;
  }

  static String? validatePassword(
    String? value,
    String Function(String) getText, {
    int minLength = 8,
    bool checkUppercase = true,
    bool checkLowercase = true,
    bool checkDigit = true,
  }) {
    if (value == null || value.isEmpty) {
      return getText('password_required');
    }
    if (value.length < minLength) {
      return getText('password_min_length');
    }
    if (checkUppercase && !RegExp(r'[A-Z]').hasMatch(value)) {
      return getText('password_uppercase');
    }
    if (checkLowercase && !RegExp(r'[a-z]').hasMatch(value)) {
      return getText('password_lowercase');
    }
    if (checkDigit && !RegExp(r'[0-9]').hasMatch(value)) {
      return getText('password_digit');
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? value,
    String Function(String) getText,
    String password,
  ) {
    if (value == null || value.isEmpty) {
      return getText('confirm_password_required');
    }
    if (value != password) {
      return getText('passwords_do_not_match');
    }
    return null;
  }
}
