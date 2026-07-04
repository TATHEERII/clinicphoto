import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/localization/app_localization.dart';
import '../core/responsive_metrics.dart';
import '../services/auth_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/keyboard_actions.dart';
import '../widgets/adaptive_app_bar.dart';
import '../widgets/responsive_container.dart';
import '../widgets/platform_support_contact.dart';

class VerificationPromptPage extends StatefulWidget {
  final String email;
  final bool isFirstTime;

  const VerificationPromptPage({
    super.key,
    required this.email,
    this.isFirstTime = true,
  });

  @override
  State<VerificationPromptPage> createState() => _VerificationPromptPageState();
}

class _VerificationPromptPageState extends State<VerificationPromptPage> {
  final _authService = AuthService();
  bool _isResending = false;
  String? _resendMessage;
  bool _resendSuccess = false;

  Future<void> _handleResend() async {
    setState(() {
      _isResending = true;
      _resendMessage = null;
    });

    try {
      await _authService.resendConfirmationEmail(email: widget.email);
      if (!mounted) return;
      setState(() {
        _resendMessage = 'Confirmation email resent to ${widget.email}';
        _resendSuccess = true;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _resendMessage = e.message;
        _resendSuccess = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resendMessage = 'Failed to resend email. Please try again.';
        _resendSuccess = false;
      });
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final metrics = ResponsiveMetrics.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        Navigator.pushReplacementNamed(context, '/login');
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AdaptiveAppBar(
            title: l10n.get('verify_email_title'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed:
                  () => Navigator.pushReplacementNamed(context, '/login'),
            ),
          ),
          body: SafeArea(
            child: OnboardingKeyboardActions(
              onSubmit: () => Navigator.pushReplacementNamed(context, '/login'),
              onBack: () => Navigator.pushReplacementNamed(context, '/login'),
              child: ResponsiveContainer(
                padding: EdgeInsets.symmetric(
                  horizontal: metrics.horizontalPadding,
                ),
                child: FocusTraversalGroup(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.mark_email_unread_outlined,
                            size: 80,
                            color: theme.primaryColor,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.get('verify_email_title'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.isFirstTime
                                ? l10n.get('verify_email_subtitle')
                                : l10n.get('verify_email_unconfirmed_subtitle'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  color: Colors.blue.shade700,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.email,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue.shade900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (_resendMessage != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color:
                                    _resendSuccess
                                        ? Colors.green.shade50
                                        : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color:
                                      _resendSuccess
                                          ? Colors.green.shade200
                                          : Colors.red.shade200,
                                ),
                              ),
                              child: Text(
                                _resendMessage!,
                                style: TextStyle(
                                  color:
                                      _resendSuccess
                                          ? Colors.green.shade700
                                          : Colors.red.shade700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          CustomButton(
                            text: l10n.get('verify_email_cta'),
                            isLoading: false,
                            icon: Icons.check_circle_outline,
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/login');
                            },
                          ),
                          const SizedBox(height: 12),
                          CustomButton(
                            text: l10n.get('resend_email'),
                            isLoading: _isResending,
                            icon: Icons.refresh,
                            onPressed: _isResending ? null : _handleResend,
                            isSecondary: true,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.get('verify_email_hint'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          PlatformSupportContact(
                            onMobile: 'https://wa.me/923008932525',
                            onDesktop: 'mailto:imranafmdc@gmail.com',
                            onWeb: 'mailto:imranafmdc@gmail.com',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
