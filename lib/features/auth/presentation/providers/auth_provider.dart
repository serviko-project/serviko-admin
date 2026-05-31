import 'package:flutter_riverpod/legacy.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  AuthState({this.isLoading = false, this.error, this.isAuthenticated = false});
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState());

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
      state = AuthState(isAuthenticated: true);
    } else {
      state = AuthState(error: 'Invalid admin credentials');
    }
  }

  // Clear authentication state
  void logout() {
    state = AuthState(isAuthenticated: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
