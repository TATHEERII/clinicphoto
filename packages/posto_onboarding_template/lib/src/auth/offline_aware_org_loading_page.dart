import 'dart:async';
import 'package:flutter/material.dart';
import 'package:posto_onboarding_template/src/services/auth_service.dart';
import 'package:posto_onboarding_template/src/services/connectivity_service.dart';
import 'package:posto_onboarding_template/src/auth/suspended_tenant_page.dart';
import 'package:posto_onboarding_template/src/core/platform_page_route.dart';
import 'package:posto_onboarding_template/src/services/locale_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OfflineAwareOrgLoadingPage extends StatefulWidget {
  const OfflineAwareOrgLoadingPage({super.key});

  @override
  State<OfflineAwareOrgLoadingPage> createState() =>
      _OfflineAwareOrgLoadingPageState();
}

class _OfflineAwareOrgLoadingPageState
    extends State<OfflineAwareOrgLoadingPage> {
  final _authService = AuthService();
  final _connectivityService = ConnectivityService();
  String? _errorMessage;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOrgs());
  }

  Future<void> _checkOrgs() async {
    if (!_authService.isAuthenticated) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    await _connectivityService.ensureReady();
    final isOnline = _connectivityService.isOnline;

    if (!isOnline) {
      if (!mounted) return;
      setState(() => _isOffline = true);
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dashboard');
      return;
    }

    try {
      final orgs = await _authService.loadUserOrganizations();
      if (!mounted) return;

      if (orgs.isEmpty) {
        Navigator.pushReplacementNamed(context, '/signup');
      } else if (orgs.length == 1) {
        final org = orgs.first;
        _authService.setCurrentOrganization(org.id, role: org.role);
        await LocaleState().setLocale(Locale(org.language));
        if (!mounted) return;

        final isSuspended = await _checkTenantSuspension(org.id);
        if (isSuspended) return;

        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/org-select');
      }
    } catch (error) {
      if (!mounted) return;
      final message = error.toString();
      if (message.contains('SocketException') ||
          message.contains('Failed host lookup') ||
          message.contains('No such host') ||
          message.contains('HandshakeException') ||
          message.contains('Connection refused')) {
        setState(() => _isOffline = true);
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        setState(() => _errorMessage = message);
      }
    }
  }

  Future<bool> _checkTenantSuspension(String orgId) async {
    try {
      final response = await Supabase.instance.client
          .from('tenant_plans')
          .select('status')
          .eq('organization_id', orgId)
          .eq('status', 'suspended')
          .limit(1);

      final list = response as List;
      if (list.isEmpty) return false;

      if (!mounted) return true;
      Navigator.pushReplacement(
        context,
        createPlatformPageRoute(
          builder:
              (_) => SuspendedTenantPage(
                organizationId: orgId,
                onSignOut: _handleSignOut,
              ),
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _handleSignOut() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_errorMessage != null) return _buildErrorColumn();
    if (_isOffline) return _buildOfflineColumn();
    return _buildLoadingColumn();
  }

  Widget _buildLoadingColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.store, size: 64, color: Color(0xFF2563EB)),
        const SizedBox(height: 16),
        const Text(
          'Posto POS',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2563EB),
          ),
        ),
        const SizedBox(height: 24),
        const CircularProgressIndicator(color: Color(0xFF2563EB)),
        const SizedBox(height: 16),
        const Text('Loading your workspace...'),
      ],
    );
  }

  Widget _buildOfflineColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.wifi_off, size: 64, color: Colors.orange.shade700),
        const SizedBox(height: 16),
        const Text(
          'Posto POS',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2563EB),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'You are offline',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "Don't worry — you can still use the app.\n"
          "Data will sync when you're back online.",
          style: TextStyle(color: Colors.grey.shade600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        const CircularProgressIndicator(color: Color(0xFF2563EB)),
        const SizedBox(height: 16),
        const Text('Loading dashboard in offline mode...'),
      ],
    );
  }

  Widget _buildErrorColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.store, size: 64, color: Color(0xFF2563EB)),
        const SizedBox(height: 16),
        const Text(
          'Posto POS',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2563EB),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Unable to load your workspace',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          _errorMessage!,
          style: TextStyle(color: Colors.grey.shade600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _isOffline = false;
                });
                _checkOrgs();
              },
              child: const Text('Retry'),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: _handleSignOut,
              child: const Text('Sign out'),
            ),
          ],
        ),
      ],
    );
  }
}
