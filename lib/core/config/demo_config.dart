// Demo Configuration
abstract final class DemoConfig {
  static const bool useDemoMode = bool.fromEnvironment(
    'USE_DEMO_MODE',
    defaultValue: true,
  );

  static const String demoEmail = String.fromEnvironment(
    'ADMIN_EMAIL',
    defaultValue: 'admin@serviko.com',
  );

  static const String demoPassword = String.fromEnvironment(
    'ADMIN_PASSWORD',
    defaultValue: 'admin123',
  );

  static const Duration demoSessionDuration = Duration(hours: 24);

  static const String demoEnvironmentNotice =
      'Demo environment – Not intended for production use.';
}
