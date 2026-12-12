import 'package:flutter_test/flutter_test.dart';
import 'package:posto_onboarding_template/src/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-public-key',
      authOptions: FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        pkceAsyncStorage: _EmptyAsyncStorage(),
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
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

class _EmptyAsyncStorage extends GotrueAsyncStorage {
  const _EmptyAsyncStorage();

  @override
  Future<String?> getItem({required String key}) async => null;

  @override
  Future<void> setItem({required String key, required String value}) async {}

  @override
  Future<void> removeItem({required String key}) async {}
}
