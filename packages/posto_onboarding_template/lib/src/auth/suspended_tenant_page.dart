import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/responsive_metrics.dart';
import '../widgets/adaptive_app_bar.dart';
import '../widgets/responsive_container.dart';
import '../widgets/platform_support_contact.dart';

class SuspendedTenantPage extends StatelessWidget {
  final String organizationId;
  final VoidCallback onSignOut;

  const SuspendedTenantPage({
    super.key,
    required this.organizationId,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        onSignOut();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AdaptiveAppBar(
            title: 'Account Suspended',
            automaticallyImplyLeading: false,
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              padding: EdgeInsets.symmetric(
                horizontal: metrics.horizontalPadding,
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.block, size: 80, color: Colors.red.shade600),
                      const SizedBox(height: 24),
                      const Text(
                        'Account Suspended',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Your organization's plan has been suspended.\n"
                        'Please contact support to regain access.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.logout),
                          label: const Text('Sign Out'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: onSignOut,
                        ),
                      ),
                      const SizedBox(height: 20),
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
    );
  }
}
