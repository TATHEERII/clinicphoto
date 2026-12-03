import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/feature_registry.dart';
import '../services/locale_state.dart';
import '../services/organization_service.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;
  final OrganizationService _orgService = OrganizationService();
  final FeatureRegistry _featureRegistry = FeatureRegistry();

  String? _currentOrganizationId;
  String _currentRole = 'unknown';
  bool _forceSignedOut = false;

  String? get currentOrganizationId => _currentOrganizationId;
  String get currentRole => _currentRole;

  /// Returns true only if there is a valid session and we haven't
  /// been force-signed-out (used when network signOut fails).
  bool get isAuthenticated => !_forceSignedOut && currentSession != null;

  /// Clears the local authenticated state without contacting the server.
  /// Used when the Supabase signOut API call fails due to network error,
  /// preventing LoginPage from detecting a stale session and redirecting
  /// back to the suspension check.
  void forceSignOut() {
    _forceSignedOut = true;
    clearCurrentOrganization();
    _featureRegistry.clearTenant();
  }

  void setCurrentOrganization(String orgId, {String role = 'unknown'}) {
    _currentOrganizationId = orgId;
    _currentRole = role;
  }

  void clearCurrentOrganization() {
    _currentOrganizationId = null;
    _currentRole = 'unknown';
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    clearCurrentOrganization();
    _featureRegistry.clearTenant();
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    // A successful sign-in means any prior force-sign-out (used to break a
    // stale-session redirect loop) must no longer apply.
    _forceSignedOut = false;
    return response;
  }

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required');
    }
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: data,
      emailRedirectTo: buildRedirectUrl(path: '/email-confirmed'),
    );
    _forceSignedOut = false;
    return response;
  }

  /// Returns the appropriate redirect URL for the current app origin.
  String buildRedirectUrl({required String path}) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final baseUri = Uri.base;
    final isWebOrigin = baseUri.scheme == 'http' || baseUri.scheme == 'https';

    if (isWebOrigin) {
      final origin = baseUri.origin;
      return '$origin$normalizedPath';
    }

    return 'https://lxwrwhsdauzryjtemfnq.supabase.co$normalizedPath';
  }

  Uri _normalizeRecoveryUri(Uri uri) {
    if (uri.path.toLowerCase() == '/reset-password' &&
        uri.queryParameters.containsKey('code')) {
      return uri.replace(fragment: '');
    }

    if (uri.hasFragment) {
      final fragment = uri.fragment;
      final fragmentParams = Uri.splitQueryString(fragment);
      if (fragmentParams.containsKey('access_token') &&
          fragmentParams['type'] == 'recovery') {
        return uri.replace(
          path: '/reset-password',
          query: fragment,
          fragment: '',
        );
      }

      if (fragment.startsWith('/')) {
        final fragmentUri = Uri.parse(fragment);
        if (fragmentUri.path.toLowerCase() == '/reset-password' &&
            fragmentUri.queryParameters.containsKey('code')) {
          return fragmentUri;
        }
      }
    }

    return uri;
  }

  bool isPasswordRecoveryCallback(Uri uri) {
    final normalizedUri = _normalizeRecoveryUri(uri);
    final hasCode = normalizedUri.queryParameters.containsKey('code');
    final hasAccessToken = normalizedUri.queryParameters.containsKey(
      'access_token',
    );
    final isRecoveryType = normalizedUri.queryParameters['type'] == 'recovery';

    return normalizedUri.path.toLowerCase() == '/reset-password' &&
        ((hasCode || (hasAccessToken && isRecoveryType)) ||
            normalizedUri.queryParameters['type'] == 'recovery');
  }

  Future<void> exchangeRecoveryCode(Uri uri) async {
    final normalizedUri = _normalizeRecoveryUri(uri);
    if (!isPasswordRecoveryCallback(normalizedUri)) return;

    try {
      await _supabase.auth.getSessionFromUrl(normalizedUri);
    } catch (_) {
      // The page will still render and surface the recovery error if the link is invalid.
    }
  }

  /// Returns true if the current user's email has not been confirmed yet.
  bool get needsEmailConfirmation {
    final user = currentUser;
    if (user == null) return false;
    return user.emailConfirmedAt == null;
  }

  @Deprecated('Use createOrganizationFromState(OnboardingState) instead')
  Future<Organization> createOrganizationAfterSignUp({
    required String name,
    required String businessType,
    required String language,
    List<String> features = const [],
  }) async {
    return createOrganizationFromState(
      name: name,
      businessType: businessType,
      language: language,
      features: features,
    );
  }

  Future<bool> isOrgNameAvailable(String name) async {
    final exists = await _supabase.rpc(
      'check_org_name_exists',
      params: {'p_name': name},
    );
    return !(exists as bool);
  }

  bool _suppressAuthNavigation = false;
  DateTime? _suppressUntil;

  void suppressAuthNavigation(Duration duration) {
    _suppressUntil = DateTime.now().add(duration);
    _suppressAuthNavigation = true;
  }

  bool get shouldSuppressNavigation {
    if (!_suppressAuthNavigation) return false;
    if (_suppressUntil != null && DateTime.now().isAfter(_suppressUntil!)) {
      _suppressAuthNavigation = false;
      _suppressUntil = null;
      return false;
    }
    return true;
  }

  Future<bool> isEmailAvailable(String email) async {
    suppressAuthNavigation(const Duration(seconds: 15));
    try {
      final exists = await _supabase.rpc(
        'check_email_exists',
        params: {'p_email': email},
      );
      return !(exists as bool);
    } catch (_) {
      return isEmailAvailableNoSideEffect(email);
    }
  }

  /// Check email availability WITHOUT creating a session by using
  /// a lightweight auth sign-in attempt with a dummy password.
  Future<bool> isEmailAvailableNoSideEffect(String email) async {
    suppressAuthNavigation(const Duration(seconds: 15));
    try {
      await _supabase.auth.signInWithPassword(
        email: email,
        password: '___check_impossible___',
      );
      return false;
    } on AuthApiException catch (e) {
      final code = e.code?.toLowerCase() ?? '';
      if (code.contains('already') ||
          code.contains('exists') ||
          code.contains('duplicate') ||
          code.contains('user_already_exists')) {
        return false;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  Future<Organization> createOrganizationFromState({
    required String name,
    required String businessType,
    required String language,
    List<String> features = const [],
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User not authenticated');

    final response = await _supabase.rpc(
      'create_organization',
      params: {
        'org_name': name,
        'biz_types': businessType,
        'features': features,
        'p_language': language,
      },
    );

    final org = Organization.fromMap(response as Map<String, dynamic>);
    setCurrentOrganization(org.id, role: org.role);
    _featureRegistry.setTenant(org.id, org.businessTypes, org.tenantFeatures);
    await LocaleState().setLocale(Locale(org.language));
    return org;
  }

  Future<List<Organization>> loadUserOrganizations() async {
    final orgs = await _orgService.getUserOrganizations();

    if (orgs.length == 1 && _currentOrganizationId == null) {
      final org = orgs.first;
      setCurrentOrganization(org.id, role: org.role);
      _featureRegistry.setTenant(org.id, org.businessTypes, org.tenantFeatures);
      await LocaleState().setLocale(Locale(org.language));
    }

    return orgs;
  }

  Future<void> resendConfirmationEmail({required String email}) async {
    await _supabase.auth.resend(type: OtpType.signup, email: email);
  }

  Future<void> resetPassword({required String email}) async {
    await _supabase.auth.resetPasswordForEmail(
      email,
      redirectTo: buildRedirectUrl(path: '/reset-password'),
    );
  }

  Future<UserResponse?> updatePassword({required String newPassword}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    return await _supabase.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } finally {
      clearCurrentOrganization();
      _featureRegistry.clearTenant();
    }
  }

  Session? get currentSession => _supabase.auth.currentSession;
  User? get currentUser => _supabase.auth.currentUser;
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
