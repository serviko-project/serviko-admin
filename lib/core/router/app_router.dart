import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviko_admin/features/auth/presentation/screens/login_screen.dart';
import 'package:serviko_admin/features/auth/presentation/providers/auth_provider.dart';
import 'package:serviko_admin/features/dashboard/presentation/screens/dashboard_layout.dart';
import 'package:serviko_admin/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:serviko_admin/features/providers/presentation/screens/providers_screen.dart';
import 'package:serviko_admin/features/providers/presentation/screens/provider_details_screen.dart';
import 'package:serviko_admin/features/categories/presentation/screens/categories_screen.dart';
import 'package:serviko_admin/features/category_requests/presentation/screens/category_requests_screen.dart';

// Navigator Keys
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

// Notifies GoRouter when demo session state changes
class RouterTransitionNotifier extends ChangeNotifier {
  RouterTransitionNotifier(Ref ref) {
    ref.listen(authProvider, (previous, next) {
      if (previous?.isDemoAuthenticated != next.isDemoAuthenticated) {
        notifyListeners();
      }
    });
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final listenable = RouterTransitionNotifier(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    refreshListenable: listenable,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isExpired = authState.isSessionExpired;
      if (isExpired) {
        Future.microtask(
          () => ref
              .read(authProvider.notifier)
              .logout(
                reason:
                    'Your 24-hour demo session expired. Please sign in again.',
              ),
        );
      }

      final isAuthenticated = authState.isDemoAuthenticated && !isExpired;
      final path = state.uri.path;
      final isLoggingIn = path == '/login';

      if (!isAuthenticated) {
        return isLoggingIn ? null : '/login';
      }

      if (isLoggingIn || path == '/' || path.isEmpty) {
        return '/dashboard';
      }

      return null;
    },
    errorBuilder: (context, state) {
      final isAuthenticated = ref.read(authProvider).isDemoAuthenticated;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.go(isAuthenticated ? '/dashboard' : '/login');
        }
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    },
    routes: [
      GoRoute(
        name: 'login',
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return DashboardLayout(child: child);
        },
        routes: [
          GoRoute(
            name: 'dashboard',
            path: '/dashboard',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            name: 'providers',
            path: '/providers',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProvidersScreen()),
          ),
          GoRoute(
            name: 'categories',
            path: '/categories',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CategoriesScreen()),
          ),
          GoRoute(
            name: 'category-requests',
            path: '/category-requests',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CategoryRequestsScreen()),
          ),
          GoRoute(
            name: 'provider_details',
            path: '/providers/:id',
            pageBuilder: (context, state) {
              final id = state.pathParameters['id']!;
              return NoTransitionPage(
                child: ProviderDetailsScreen(providerId: id),
              );
            },
          ),
        ],
      ),
    ],
  );
});
