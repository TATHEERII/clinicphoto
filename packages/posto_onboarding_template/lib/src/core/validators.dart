import 'dart:core';
import 'package:flutter/services.dart';

class AppValidators {
  static final RegExp emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
  static final RegExp phoneRegex = RegExp(r'^\+?[0-9\s]+$');

  static bool isValidEmail(String email) => emailRegex.hasMatch(email.trim());

  static bool isValidPhone(String phone) => phoneRegex.hasMatch(phone.trim());

  static String? validateEmail(String? value, String Function(String) getText) {
    if (value == null || value.trim().isEmpty) {
      return getText('email_required');
    }
    if (!isValidEmail(value)) {
      return getText('email_invalid');
    }
    return null;
  }

  static String? validatePhone(String? value, String Function(String) getText) {
    if (value == null || value.trim().isEmpty) {
      return getText('phone_required');
    }
    if (!isValidPhone(value)) {
      return getText('phone_invalid');
    }
    return null;
  }

  static String formatPhone(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '92${digits.substring(1)}';
    }
    if (!digits.startsWith('92')) {
      digits = '92$digits';
    }
    return '+$digits';
  }

  static String formatPhoneDisplay(String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length == 12 && digits.startsWith('92')) {
      return '+92 ${digits.substring(2, 5)} ${digits.substring(5, 8)} ${digits.substring(8)}';
    }
    return phone;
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

class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.length == 12 && digits.startsWith('92')) {
      final formatted =
          '+92 ${digits.substring(2, 5)} ${digits.substring(5, 8)} ${digits.substring(8)}';
      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    return newValue;
  }
}
