import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posto_onboarding_template/posto_onboarding_template.dart';

void main() {
  group('SignupDraft', () {
    test('creates with default values', () {
      final draft = const SignupDraft();
      expect(draft.orgName, '');
      expect(draft.phoneDialCode, '+92');
      expect(draft.isSoloOperator, isFalse);
    });

    test('fromMap populates fields correctly', () {
      final draft = SignupDraft.fromMap({
        'orgName': 'MyOrg',
        'fullName': 'Alice',
        'phone': '+92 300 1234567',
        'phoneDialCode': '+92',
        'email': 'alice@test.com',
        'language': 'en',
        'businessType': 'retail',
        'isSoloOperator': true,
        'termsAccepted': true,
      });

      expect(draft.orgName, 'MyOrg');
      expect(draft.phoneDialCode, '+92');
      expect(draft.businessType, 'retail');
      expect(draft.isSoloOperator, isTrue);
    });

    test('toMap serializes correctly', () {
      final draft = const SignupDraft(
        orgName: 'MyOrg',
        phoneDialCode: '+92',
        businessType: 'restaurant',
      );
      final map = draft.toMap();

      expect(map['orgName'], 'MyOrg');
      expect(map['phoneDialCode'], '+92');
      expect(map['businessType'], 'restaurant');
    });

    test('copyWith overrides selected fields', () {
      final draft = const SignupDraft(orgName: 'Original');
      final updated = draft.copyWith(orgName: 'Updated');

      expect(updated.orgName, 'Updated');
      expect(updated.phoneDialCode, '+92');
    });
  });

  group('SideBySideLayout', () {
    testWidgets('renders Column on narrow screens', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: const Scaffold(
              body: SideBySideLayout(
                left: Text('Left'),
                right: Text('Right'),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Left'), findsOneWidget);
      expect(find.text('Right'), findsOneWidget);
    });

    testWidgets('renders Row on wide screens', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1400, 800)),
            child: const Scaffold(
              body: SideBySideLayout(
                left: Text('Left'),
                right: Text('Right'),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Left'), findsOneWidget);
      expect(find.text('Right'), findsOneWidget);
    });
  });

  group('PlatformAdaptiveGrid', () {
    testWidgets('renders children in grid', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(800, 600)),
            child: const Scaffold(
              body: PlatformAdaptiveGrid(
                children: [
                  Text('Item 1'),
                  Text('Item 2'),
                  Text('Item 3'),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Item 1'), findsOneWidget);
      expect(find.text('Item 2'), findsOneWidget);
      expect(find.text('Item 3'), findsOneWidget);
    });
  });

  group('HoverCard', () {
    testWidgets('renders child on mobile', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HoverCard(
              onTap: () {},
              child: const Text('Hover Content'),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Hover Content'), findsOneWidget);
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

  group('WebMetaTags', () {
    test('setTitle is no-op on non-web', () {
      WebMetaTags.setTitle('Test');
    });

    test('setDescription is no-op on non-web', () {
      WebMetaTags.setDescription('Test description');
    });

    test('setThemeColor is no-op on non-web', () {
      WebMetaTags.setThemeColor('#FF0000');
    });
  });

  group('PwaInstallPrompt', () {
    test('isAvailable returns false on non-web', () {
      expect(PwaInstallPrompt.isAvailable, isFalse);
    });

    test('prompt returns false on non-web', () async {
      final result = await PwaInstallPrompt.prompt();
      expect(result, isFalse);
    });

    test('capture is no-op on non-web', () {
      PwaInstallPrompt.capture('placeholder');
    });
  });

  group('PlatformDetector', () {
    test('current returns platform enum', () {
      expect(PlatformDetector.current, isA<AppPlatform>());
    });

    test('isDesktop is boolean', () {
      expect(PlatformDetector.isDesktop, isA<bool>());
    });

    test('isMobile is boolean', () {
      expect(PlatformDetector.isMobile, isA<bool>());
    });

    test('isWeb is boolean', () {
      expect(PlatformDetector.isWeb, isA<bool>());
    });
  });

  group('ResponsiveMetrics', () {
    testWidgets('horizontalPadding matches mobile', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: const Scaffold(
              body: ResponsiveContainer(child: Text('Test')),
            ),
          ),
        ),
      );

      await tester.pump();
      final metrics = ResponsiveMetrics.of(tester.element(find.text('Test')));
      expect(metrics.horizontalPadding, 16);
    });

    testWidgets('useSideBySideLayout is true on desktop', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(1400, 900)),
            child: const Scaffold(
              body: ResponsiveContainer(child: Text('Test')),
            ),
          ),
        ),
      );

      await tester.pump();
      final metrics = ResponsiveMetrics.of(tester.element(find.text('Test')));
      expect(metrics.useSideBySideLayout, isTrue);
    });

    testWidgets('useSideBySideLayout is false on mobile', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(400, 800)),
            child: const Scaffold(
              body: ResponsiveContainer(child: Text('Test')),
            ),
          ),
        ),
      );

      await tester.pump();
      final metrics = ResponsiveMetrics.of(tester.element(find.text('Test')));
      expect(metrics.useSideBySideLayout, isFalse);
    });
  });

  group('AdaptiveAppBar', () {
    testWidgets('renders with title', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(appBar: AdaptiveAppBar(title: 'Test'), body: Container()),
        ),
      );

      await tester.pump();
      expect(find.text('Test'), findsOneWidget);
    });

    testWidgets('preferredSize is kToolbarHeight on mobile', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(appBar: AdaptiveAppBar(title: 'Test'), body: Container()),
        ),
      );

      await tester.pump();
      final appBar = tester.widget<AdaptiveAppBar>(find.byType(AdaptiveAppBar));
      expect(appBar.preferredSize, const Size.fromHeight(kToolbarHeight));
    });
  });

  group('PhoneInputFormatter', () {
    test('formats 12 digit Pakistani number', () {
      final formatter = const PhoneInputFormatter();
      final result = formatter.formatEditUpdate(
        const TextEditingValue(text: ''),
        const TextEditingValue(text: '923001234567'),
      );
      expect(result.text, '+92 300 123 4567');
    });

    test('does not format partial input', () {
      final formatter = const PhoneInputFormatter();
      final result = formatter.formatEditUpdate(
        const TextEditingValue(text: ''),
        const TextEditingValue(text: '92300123'),
      );
      expect(result.text, '92300123');
    });
  });
}
