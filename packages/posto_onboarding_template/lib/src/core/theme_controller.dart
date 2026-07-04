import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posto_onboarding_template/src/core/onboarding_notifier.dart';

final themeControllerProvider = Provider<String?>((ref) {
  final language = ref.watch(onboardingStateProvider).language;
  return language == 'ur' ? 'NotoNastaliqUrdu' : null;
});
