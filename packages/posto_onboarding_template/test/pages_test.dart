import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posto_onboarding_template/posto_onboarding_template.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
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

  group('AuthGate', () {
    testWidgets('renders branded loader', (tester) async {
      final container = ProviderContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: AuthGate(),
          ),
        ),
      );

      await tester.pump();
      expect(find.byIcon(Icons.store), findsOneWidget);
      expect(find.text('Posto POS'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('OnboardingAccountPage', () {
    testWidgets('renders form fields', (tester) async {
      final container = ProviderContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: OnboardingAccountPage(),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(Form), findsOneWidget);
    });
  });

  group('OperatorSelectionPage', () {
    testWidgets('renders solo and multi operator options', (tester) async {
      final container = ProviderContainer();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: OperatorSelectionPage(),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Solo Operator'), findsOneWidget);
      expect(find.text('Multi-Operator'), findsOneWidget);
    });
  });

  group('OnboardingCompletePage', () {
    testWidgets('renders success animation and navigates to dashboard', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routes: {'/dashboard': (_) => const Scaffold(body: Text('Dashboard'))},
          home: OnboardingCompletePage(
            result: OnboardingResult(
              businessType: 'retail',
              isMultiOperator: false,
              language: 'en',
              selectedFeatures: const [],
              platform: AppPlatform.mobile,
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byIcon(Icons.check), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard'), findsOneWidget);
    });
  });

  group('ResponsiveContainer', () {
    testWidgets('constrains width on desktop', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1400, 800)),
            child: const Scaffold(
              body: ResponsiveContainer(
                child: SizedBox(width: 800, height: 100),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      final renderBox = tester.renderObject<RenderBox>(
        find.byType(ResponsiveContainer),
      );
      expect(renderBox.size.width, lessThanOrEqualTo(1200));
    });
  });

  group('OnboardingResult', () {
    test('creates correctly', () {
      final result = OnboardingResult(
        businessType: 'restaurant',
        isMultiOperator: true,
        language: 'ur',
        selectedFeatures: const ['feature1'],
        platform: AppPlatform.mobile,
      );

      expect(result.businessType, 'restaurant');
      expect(result.isMultiOperator, isTrue);
      expect(result.language, 'ur');
      expect(result.platform, AppPlatform.mobile);
    });
  });

  group('OnboardingStepSwitcher', () {
    testWidgets('animates between children', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OnboardingStepSwitcher(
              child: Container(key: const ValueKey('first'), color: Colors.red),
            ),
          ),
        ),
      );

      expect(find.byType(Container), findsOneWidget);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    });
  });

  group('AdaptiveIcon', () {
    testWidgets('renders icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveIcon(icon: Icons.star, size: 32, color: Colors.amber),
          ),
        ),
      );

      await tester.pump();
      expect(find.byIcon(Icons.star), findsOneWidget);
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
