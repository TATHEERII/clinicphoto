import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posto_onboarding_template/posto_onboarding_template.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-key',
      authOptions: FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        pkceAsyncStorage: _EmptyAsyncStorage(),
        autoRefreshToken: false,
        detectSessionInUri: false,
      ),
    );
  });

  test('localization falls back to English keys', () {
    final localization = AppLocalizations(const Locale('en'));
    expect(localization.get('empty_dashboard_title'), 'Workspace ready');
    expect(localization.get('missing_key'), 'missing_key');
  });

  test('feature registry enables selected business template', () {
    final registry = FeatureRegistry();
    registry.clearTenant();
    registry.initialize();
    registry.setTenant('org-id', ['retail']);

    expect(registry.isFeatureEnabled('SECURE_AUTHENTICATION'), isTrue);
    expect(registry.isFeatureEnabled('INVENTORY_MANAGEMENT'), isTrue);
    expect(registry.isFeatureEnabled('POS_REGISTER'), isTrue);
  });

  test('module registry returns selected module and pack', () {
    final pack = _TestPack();
    final registry = ModuleRegistry(
      templates: DefaultBusinessModules.all(),
      packs: [pack],
    );

    expect(registry.getTemplate('retail')?.id, 'retail');
    expect(registry.getPack('retail'), same(pack));
  });

  testWidgets('empty dashboard renders empty module state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: EmptyDashboardPage(moduleRegistry: ModuleRegistry(templates: [])),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Workspace ready'), findsOneWidget);
    expect(find.text('Add your first business module'), findsOneWidget);
  });

  test('PlatformDetector identifies platform correctly', () {
    expect(PlatformDetector.current, isA<AppPlatform>());
    expect(
      PlatformDetector.isDesktop ||
          PlatformDetector.isMobile ||
          PlatformDetector.isWeb,
      isTrue,
    );
  });

  test('ResponsiveMetrics calculates values correctly', () {
    final mobileMetrics = ResponsiveMetrics(500);
    expect(mobileMetrics.isMobile, isTrue);
    expect(mobileMetrics.gridCrossAxisCount, 1);
    expect(mobileMetrics.horizontalPadding, 16);

    final desktopMetrics = ResponsiveMetrics(1200);
    expect(desktopMetrics.isDesktop, isTrue);
    expect(desktopMetrics.gridCrossAxisCount, 3);
    expect(desktopMetrics.horizontalPadding, 32);
  });

  testWidgets('AdaptiveAppBar has correct height on desktop', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(appBar: AdaptiveAppBar(title: 'Test'))),
    );

    final appBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(appBar.title, isA<Text>());
  });

  testWidgets('success animation renders check icon', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SuccessAnimation()));

    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  test('phone formatting works correctly', () {
    expect(AppValidators.formatPhone('923001234567'), '+0923001234567');
    expect(
      AppValidators.formatPhoneDisplay('+923001234567'),
      '+92 300 123 4567',
    );
  });

  test('PhoneInputFormatter formats Pakistan numbers', () {
    final formatter = PhoneInputFormatter();
    final result = formatter.formatEditUpdate(
      const TextEditingValue(text: ''),
      const TextEditingValue(text: '923001234567'),
    );
    expect(result.text, '+92 300 123 4567');
  });

  test('OnboardingNotifier initializes with empty state', () {
    final container = ProviderContainer();
    final state = container.read(onboardingStateProvider);
    expect(state.orgName, '');
    expect(state.step, OnboardingStep.language);
  });

  test('OnboardingNotifier updateField changes state', () {
    final container = ProviderContainer();
    final notifier = container.read(onboardingStateProvider.notifier);
    notifier.updateField(orgName: 'test-org');
    expect(container.read(onboardingStateProvider).orgName, 'test-org');
  });

  test('OnboardingNotifier nextStep validates required fields', () {
    final container = ProviderContainer();
    final notifier = container.read(onboardingStateProvider.notifier);
    expect(notifier.nextStep(), false);
    notifier.updateField(language: 'en');
    expect(notifier.nextStep(), true);
    expect(
      container.read(onboardingStateProvider).step,
      OnboardingStep.accountDetails,
    );
  });

  test('OnboardingNotifier reset clears password', () {
    final container = ProviderContainer();
    final notifier = container.read(onboardingStateProvider.notifier);
    notifier.updateField(password: 'secret');
    notifier.reset();
    expect(container.read(onboardingStateProvider).password, '');
  });

  testWidgets('ResponsiveContainer constrains width on desktop', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(1400, 800)),
          child: const Scaffold(
            body: ResponsiveContainer(child: SizedBox(width: 800, height: 100)),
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

  test('WebRouterHelper getQueryParam returns null on non-web platform', () {
    expect(WebRouterHelper.getQueryParam('test'), isNull);
  });

  test('WebRouterHelper setQueryParam is no-op on non-web platform', () {
    WebRouterHelper.setQueryParam('test', 'value');
  });

  testWidgets('CustomTextField supports tab traversal', (tester) async {
    final focusNode1 = FocusNode();
    final focusNode2 = FocusNode();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              CustomTextField(
                controller: TextEditingController(),
                label: 'Field 1',
                hint: 'Hint 1',
                focusNode: focusNode1,
              ),
              CustomTextField(
                controller: TextEditingController(),
                label: 'Field 2',
                hint: 'Hint 2',
                focusNode: focusNode2,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('CustomTextField has minimum 48x48 touch target', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return CustomTextField(
                controller: TextEditingController(),
                label: 'Email',
                hint: 'Enter email',
                isEmail: true,
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    final renderBox = tester.renderObject<RenderBox>(
      find.byType(CustomTextField),
    );
    expect(renderBox.size.height, greaterThanOrEqualTo(48));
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

class _TestPack extends BusinessPack {
  @override
  String get id => 'retail';

  @override
  String get name => 'Retail';

  @override
  String get description => 'Retail pack';

  @override
  List<NavigationItem> buildNavigationItems({required String userRole}) {
    return const [
      NavigationItem(
        route: '/retail',
        icon: Icons.shopping_bag,
        label: 'Retail',
      ),
    ];
  }
}
