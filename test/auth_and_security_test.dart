import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:serviko_admin/core/config/demo_config.dart';
import 'package:serviko_admin/core/error/demo_mode_exception.dart';
import 'package:serviko_admin/core/network/api_client.dart';
import 'package:serviko_admin/features/auth/presentation/providers/auth_provider.dart';
import 'package:serviko_admin/features/categories/data/repositories/demo_category_repository.dart';
import 'package:serviko_admin/features/category_requests/data/repositories/demo_category_request_repository.dart';
import 'package:serviko_admin/features/providers/data/repositories/demo_provider_repository.dart';

void main() {
  group('ApiClient security', () {
    test('does not attach X-Admin-Key header or hardcoded secrets', () {
      final client = ApiClient();
      expect(client.dio.options.headers.containsKey('X-Admin-Key'), isFalse);
      expect(client.dio.options.headers['Content-Type'], 'application/json');
    });
  });

  group('AuthNotifier demo session lifecycle', () {
    test(
      'persists 24h demo session when rememberMe is enabled and clears on logout',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final fixedNow = DateTime(2026, 4, 1, 10, 0);

        final notifier = AuthNotifier(
          prefs,
          now: () => fixedNow,
          loginDelay: Duration.zero,
        );

        await notifier.login(DemoConfig.demoEmail, DemoConfig.demoPassword);

        expect(notifier.state.isDemoAuthenticated, isTrue);
        expect(notifier.state.isDemoMode, isTrue);
        expect(prefs.getBool('is_demo_session_active'), isTrue);
        expect(
          prefs.getInt('demo_session_expires_at'),
          fixedNow.add(const Duration(hours: 24)).millisecondsSinceEpoch,
        );

        await notifier.logout();

        expect(notifier.state.isDemoAuthenticated, isFalse);
        expect(prefs.getBool('is_demo_session_active'), isNull);
        expect(prefs.getInt('demo_session_expires_at'), isNull);
      },
    );

    test('does not persist session when rememberMe is false', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final notifier = AuthNotifier(prefs, loginDelay: Duration.zero);

      notifier.setRememberMe(false);
      await notifier.login(DemoConfig.demoEmail, DemoConfig.demoPassword);

      expect(notifier.state.isDemoAuthenticated, isTrue);
      expect(prefs.getBool('is_demo_session_active'), isNull);
    });

    test('clears expired demo session and surfaces notice', () async {
      final pastExpiry = DateTime(2026, 3, 30, 9, 0);
      SharedPreferences.setMockInitialValues({
        'is_demo_session_active': true,
        'demo_session_expires_at': pastExpiry.millisecondsSinceEpoch,
        'demo_session_email': DemoConfig.demoEmail,
      });
      final prefs = await SharedPreferences.getInstance();

      final notifier = AuthNotifier(
        prefs,
        now: () => DateTime(2026, 4, 1, 10, 0),
        loginDelay: Duration.zero,
      );

      expect(notifier.state.isDemoAuthenticated, isFalse);
      expect(notifier.state.notice, isNotNull);
      expect(prefs.getBool('is_demo_session_active'), isNull);
    });

    test('clears legacy is_admin_logged_in flag on initialization', () async {
      SharedPreferences.setMockInitialValues({'is_admin_logged_in': true});
      final prefs = await SharedPreferences.getInstance();

      final notifier = AuthNotifier(prefs, loginDelay: Duration.zero);

      expect(notifier.state.isDemoAuthenticated, isFalse);
      expect(prefs.getBool('is_admin_logged_in'), isNull);
    });
  });

  group('Isolated demo repositories', () {
    test('DemoCategoryRepository provides sample data and blocks writes', () async {
      final repo = DemoCategoryRepository();
      final categories = await repo.getCategories();

      expect(categories, isNotEmpty);
      await expectLater(
        repo.createCategory(title: 'Test', iconName: 'home_rounded'),
        throwsA(isA<DemoModeRestrictedException>()),
      );
      await expectLater(
        repo.updateCategory(id: 'demo-cat-1', title: 'Changed'),
        throwsA(isA<DemoModeRestrictedException>()),
      );
      await expectLater(
        repo.deleteCategory('demo-cat-1'),
        throwsA(isA<DemoModeRestrictedException>()),
      );
    });

    test('DemoProviderRepository uses fictional records and blocks reviews', () async {
      final repo = DemoProviderRepository();
      final (providers, meta) = await repo.getProviders();

      expect(providers, isNotEmpty);
      expect(meta.total, providers.length);
      for (final p in providers) {
        expect(p.email, endsWith('@example.demo'));
      }

      final detail = await repo.getProviderById(providers.first.id);
      expect(detail.email, endsWith('@example.demo'));

      await expectLater(
        repo.reviewProvider(providers.first.id, action: 'approve'),
        throwsA(isA<DemoModeRestrictedException>()),
      );
    });

    test('DemoCategoryRequestRepository provides counts and blocks moderation', () async {
      final repo = DemoCategoryRequestRepository();
      final (requests, _) = await repo.getCategoryRequests();
      final counts = await repo.getRequestCounts();

      expect(requests, isNotEmpty);
      expect(counts.values.fold<int>(0, (sum, v) => sum + v), requests.length);

      await expectLater(
        repo.approveRequest(requests.first.id, 'home_rounded'),
        throwsA(isA<DemoModeRestrictedException>()),
      );
      await expectLater(
        repo.declineRequest(requests.first.id, 'Not needed'),
        throwsA(isA<DemoModeRestrictedException>()),
      );
    });
  });
}
