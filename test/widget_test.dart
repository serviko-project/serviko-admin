import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:serviko_admin/core/config/demo_config.dart';
import 'package:serviko_admin/core/router/app_router.dart';
import 'package:serviko_admin/features/auth/presentation/providers/auth_provider.dart';
import 'package:serviko_admin/main.dart';

void main() {
  Future<ProviderContainer> pumpAdminApp(
    WidgetTester tester, {
    Map<String, Object> initialPrefs = const {},
  }) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWith(
          (ref) => AuthNotifier(prefs, loginDelay: Duration.zero),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const ServikoAdminApp(),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('Login screen displays portfolio demo elements and notices', (
    tester,
  ) async {
    await pumpAdminApp(tester);

    expect(find.text('SERVIKO ADMIN'), findsOneWidget);
    expect(find.text('Admin Sign In'), findsOneWidget);
    expect(find.text('Serviko Operations Dashboard'), findsOneWidget);
    expect(find.text('Fill Demo Credentials'), findsOneWidget);
    expect(find.text('Sign In to Demo'), findsOneWidget);
    expect(
      find.text('Demo environment – Not intended for production use.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Fill Demo Credentials populates fields without auto-submitting or navigating',
    (tester) async {
      final container = await pumpAdminApp(tester);

      await tester.tap(find.byKey(const Key('fill_demo_credentials_button')));
      await tester.pumpAndSettle();

      final emailField = tester.widget<TextFormField>(
        find.descendant(
          of: find.byKey(const Key('login_email_field')),
          matching: find.byType(TextFormField),
        ),
      );
      final passwordField = tester.widget<TextFormField>(
        find.descendant(
          of: find.byKey(const Key('login_password_field')),
          matching: find.byType(TextFormField),
        ),
      );

      expect(emailField.controller?.text, DemoConfig.demoEmail);
      expect(passwordField.controller?.text, DemoConfig.demoPassword);
      expect(container.read(authProvider).isDemoAuthenticated, isFalse);
      expect(find.text('Sign In to Demo'), findsOneWidget);
    },
  );

  testWidgets('Invalid credentials show error and stay on login screen', (
    tester,
  ) async {
    final container = await pumpAdminApp(tester);

    await tester.enterText(
      find.byKey(const Key('login_email_field')),
      'wrong@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('login_password_field')),
      'wrongpass',
    );
    await tester.tap(find.byKey(const Key('sign_in_demo_button')));
    await tester.pumpAndSettle();

    expect(container.read(authProvider).isDemoAuthenticated, isFalse);
    expect(
      find.text(
        'Invalid demo credentials. Click "Fill Demo Credentials" and try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sign In to Demo'), findsOneWidget);
  });

  testWidgets(
    'Successful demo sign-in navigates to dashboard and logout returns to login',
    (tester) async {
      final container = await pumpAdminApp(tester);

      await tester.tap(find.byKey(const Key('fill_demo_credentials_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('sign_in_demo_button')));
      await tester.pumpAndSettle();

      expect(container.read(authProvider).isDemoAuthenticated, isTrue);
      expect(container.read(authProvider).isDemoMode, isTrue);
      expect(
        find.text(
          'Demo Mode: Displaying isolated sample data. Destructive and privileged admin actions are disabled.',
        ),
        findsOneWidget,
      );
      expect(find.text('Recent Provider Applications'), findsOneWidget);

      // Logout via sidebar button and confirm modal
      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
      await tester.pumpAndSettle();

      expect(container.read(authProvider).isDemoAuthenticated, isFalse);
      expect(find.text('Sign In to Demo'), findsOneWidget);
    },
  );

  testWidgets('Protected routes redirect unauthenticated visitors to /login', (
    tester,
  ) async {
    final container = await pumpAdminApp(tester);
    final router = container.read(routerProvider);

    router.go('/providers');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');

    router.go('/categories');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');

    router.go('/category-requests');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
  });
}
