import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:serviko_admin/core/config/demo_config.dart';
import 'package:serviko_admin/core/network/api_constants.dart';

// Demo Session State (not production auth)
class AuthState {
  final bool isLoading;
  final String? error;
  final String? notice;
  final bool isDemoAuthenticated;
  final bool isDemoMode;
  final bool rememberMe;
  final String? demoEmail;
  final DateTime? sessionExpiresAt;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.notice,
    this.isDemoAuthenticated = false,
    this.isDemoMode = false,
    this.rememberMe = true,
    this.demoEmail,
    this.sessionExpiresAt,
  });

  bool get isAuthenticated => isDemoAuthenticated;

  bool get isSessionExpired {
    if (!isDemoAuthenticated) return false;
    if (sessionExpiresAt == null) return true;
    return !DateTime.now().isBefore(sessionExpiresAt!);
  }

  AuthState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? notice,
    bool clearNotice = false,
    bool? isDemoAuthenticated,
    bool? isDemoMode,
    bool? rememberMe,
    String? demoEmail,
    bool clearDemoEmail = false,
    DateTime? sessionExpiresAt,
    bool clearSessionExpiresAt = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      notice: clearNotice ? null : (notice ?? this.notice),
      isDemoAuthenticated: isDemoAuthenticated ?? this.isDemoAuthenticated,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      rememberMe: rememberMe ?? this.rememberMe,
      demoEmail: clearDemoEmail ? null : (demoEmail ?? this.demoEmail),
      sessionExpiresAt: clearSessionExpiresAt
          ? null
          : (sessionExpiresAt ?? this.sessionExpiresAt),
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main.dart',
  );
});

// Local Demo Session Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final SharedPreferences _prefs;
  final DateTime Function() _now;
  final Duration _loginDelay;

  static const _demoSessionKey = 'is_demo_session_active';
  static const _demoExpiresAtKey = 'demo_session_expires_at';
  static const _demoEmailKey = 'demo_session_email';
  static const _sessionModeKey = 'session_is_demo_mode';
  static const _legacyAuthKey = 'is_admin_logged_in';

  AuthNotifier(
    this._prefs, {
    DateTime Function()? now,
    Duration loginDelay = const Duration(milliseconds: 500),
  }) : _now = now ?? DateTime.now,
       _loginDelay = loginDelay,
       super(const AuthState()) {
    _restoreDemoSession();
  }

  void _restoreDemoSession() {
    final hadLegacyFlag = _prefs.getBool(_legacyAuthKey) ?? false;
    if (hadLegacyFlag) {
      _prefs.remove(_legacyAuthKey);
    }

    final isSessionActive = _prefs.getBool(_demoSessionKey) ?? false;
    final expiresAtMs = _prefs.getInt(_demoExpiresAtKey);
    final storedEmail = _prefs.getString(_demoEmailKey);
    final storedIsDemo = _prefs.getBool(_sessionModeKey) ?? true;

    if (!isSessionActive) {
      return;
    }

    if (storedIsDemo != DemoConfig.useDemoMode ||
        (!DemoConfig.useDemoMode && ApiConstants.adminApiKey.isEmpty)) {
      _clearStoredSession();
      return;
    }

    if (expiresAtMs == null) {
      _clearStoredSession();
      state = const AuthState(
        notice: 'Your demo session expired. Please sign in again.',
      );
      return;
    }

    final expiresAt = DateTime.fromMillisecondsSinceEpoch(expiresAtMs);
    if (!_now().isBefore(expiresAt)) {
      _clearStoredSession();
      state = const AuthState(
        notice: 'Your 24-hour demo session expired. Please sign in again.',
      );
      return;
    }

    state = AuthState(
      isDemoAuthenticated: true,
      isDemoMode: DemoConfig.useDemoMode,
      rememberMe: true,
      demoEmail: storedEmail ?? DemoConfig.demoEmail,
      sessionExpiresAt: expiresAt,
    );
  }

  Future<void> _clearStoredSession() async {
    await _prefs.remove(_demoSessionKey);
    await _prefs.remove(_demoExpiresAtKey);
    await _prefs.remove(_demoEmailKey);
    await _prefs.remove(_sessionModeKey);
    await _prefs.remove(_legacyAuthKey);
  }

  void setRememberMe(bool value) {
    state = state.copyWith(rememberMe: value);
  }

  void clearMessages() {
    if (state.error != null || state.notice != null) {
      state = state.copyWith(clearError: true, clearNotice: true);
    }
  }

  // Validate credentials and start session
  Future<void> login(String email, String password) async {
    final remember = state.rememberMe;
    state = state.copyWith(isLoading: true, clearError: true, clearNotice: true);
    if (_loginDelay > Duration.zero) {
      await Future.delayed(_loginDelay);
    }

    if (!DemoConfig.useDemoMode && ApiConstants.adminApiKey.isEmpty) {
      state = AuthState(
        rememberMe: remember,
        error:
            'Local live mode requires --dart-define=ADMIN_API_KEY=<key> when USE_DEMO_MODE=false.',
      );
      return;
    }

    final normalizedEmail = email.trim().toLowerCase();
    final expectedEmail = DemoConfig.demoEmail.trim().toLowerCase();

    if (normalizedEmail == expectedEmail &&
        password == DemoConfig.demoPassword) {
      final expiresAt = _now().add(DemoConfig.demoSessionDuration);
      if (remember) {
        await _prefs.setBool(_demoSessionKey, true);
        await _prefs.setInt(
          _demoExpiresAtKey,
          expiresAt.millisecondsSinceEpoch,
        );
        await _prefs.setString(_demoEmailKey, DemoConfig.demoEmail);
        await _prefs.setBool(_sessionModeKey, DemoConfig.useDemoMode);
      } else {
        await _clearStoredSession();
      }

      state = AuthState(
        isDemoAuthenticated: true,
        isDemoMode: DemoConfig.useDemoMode,
        rememberMe: remember,
        demoEmail: DemoConfig.demoEmail,
        sessionExpiresAt: expiresAt,
      );
    } else {
      state = AuthState(
        rememberMe: remember,
        error: DemoConfig.useDemoMode
            ? 'Invalid demo credentials. Click "Fill Demo Credentials" and try again.'
            : 'Invalid admin credentials.',
      );
    }
  }

  // Clear authentication state
  Future<void> logout({String? reason}) async {
    await _clearStoredSession();
    state = AuthState(rememberMe: state.rememberMe, notice: reason);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthNotifier(prefs);
});

final isDemoModeProvider = Provider<bool>((ref) {
  return ref.watch(authProvider.select((state) => state.isDemoMode));
});
