import 'package:flutter_test/flutter_test.dart';
import 'package:posto_onboarding_template/src/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://lxwrwhsdauzryjtemfnq.supabase.co',
      publishableKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx4d3J3aHNkYXV6cnlqdGVtZm5xIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODE0NjI3MjksImV4cCI6MjA5NzAzODcyOX0.45wNbk7F7sHWiZWA-D7yIghrcOZXamt9TS8nG8QC_KA',
    );
  });

  group('AuthService redirect URL', () {
    test(
      'builds an app reset-password redirect URL from the current origin',
      () {
        final authService = AuthService();

        final redirectUrl = authService.buildRedirectUrl(
          path: '/reset-password',
        );

        final parsedUri = Uri.parse(redirectUrl);

        expect(redirectUrl, contains('/reset-password'));
        expect(parsedUri.path, '/reset-password');
      },
    );

    test('detects reset-password callbacks from URL code parameters', () {
      final authService = AuthService();
      final recoveryUri = Uri.parse(
        'http://localhost:52622/reset-password?code=abc123#/login',
      );

      expect(authService.isPasswordRecoveryCallback(recoveryUri), isTrue);
    });
  });
}
