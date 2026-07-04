import 'package:flutter/material.dart';
import 'dart:async';
import 'package:posto_onboarding_template/src/core/onboarding_result.dart';
import 'package:posto_onboarding_template/src/core/platform_detector.dart';
import 'package:posto_onboarding_template/src/core/app_theme.dart';
import 'package:posto_onboarding_template/src/core/web_meta_tags.dart';
import 'package:posto_onboarding_template/src/core/template_app.dart';

class OnboardingCompletePage extends StatefulWidget {
  final OnboardingResult result;
  final OnboardingCompleteCallback? onComplete;

  const OnboardingCompletePage({
    super.key,
    required this.result,
    this.onComplete,
  });

  @override
  State<OnboardingCompletePage> createState() => _OnboardingCompletePageState();
}

class _OnboardingCompletePageState extends State<OnboardingCompletePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 3), () {
        if (!mounted) return;
        widget.onComplete?.call(widget.result);
        Navigator.pushReplacementNamed(context, '/dashboard');
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    WebMetaTags.setTitle('Posto POS - Complete');
    final theme = Theme.of(context);
    final isWeb = PlatformDetector.isWeb;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _SuccessAnimation(),
              const SizedBox(height: 32),
              Text(
                'Welcome to Posto POS!',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your workspace "${widget.result.businessType}" is ready.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 48),
              if (isWeb)
                ElevatedButton(
                  onPressed: () {
                    widget.onComplete?.call(widget.result);
                    Navigator.pushReplacementNamed(context, '/dashboard');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                  ),
                  child: const Text('Go to Dashboard'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessAnimation extends StatelessWidget {
  const _SuccessAnimation();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 60, color: Colors.white),
          ),
        );
      },
    );
  }
}
