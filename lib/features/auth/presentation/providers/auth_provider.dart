import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  AuthState({this.isLoading = false, this.error, this.isAuthenticated = false});
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main.dart',
  );
});

class AuthNotifier extends StateNotifier<AuthState> {
  final SharedPreferences _prefs;
  static const _authKey = 'is_admin_logged_in';

  AuthNotifier(this._prefs)
    : super(AuthState(isAuthenticated: _prefs.getBool(_authKey) ?? false));

  Future<void> login(String email, String password) async {
    state = AuthState(isLoading: true);
    await Future.delayed(const Duration(seconds: 1));

    const adminEmail = String.fromEnvironment(
      'ADMIN_EMAIL',
      defaultValue: 'admin@serviko.com',
    );
    const adminPassword = String.fromEnvironment(
      'ADMIN_PASSWORD',
      defaultValue: 'admin123',
    );

    // Validate admin credentials
    if (email == adminEmail && password == adminPassword) {
      await _prefs.setBool(_authKey, true);
      state = AuthState(isAuthenticated: true);
    } else {
      state = AuthState(error: 'Invalid admin credentials');
    }
  }

  // Clear authentication state
  void logout() async {
    await _prefs.setBool(_authKey, false);
    state = AuthState(isAuthenticated: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthNotifier(prefs);
});
