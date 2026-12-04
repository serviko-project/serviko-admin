import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviko_admin/core/constants/app_colors.dart';
import 'package:serviko_admin/core/constants/app_sizes.dart';
import 'package:serviko_admin/core/theme/text_styles.dart';
import 'package:serviko_admin/features/auth/presentation/providers/auth_provider.dart';
import 'package:serviko_admin/features/dashboard/presentation/widgets/logout_button.dart';
import '../../../../features/category_requests/domain/entities/category_request_status.dart';
import '../../../../features/category_requests/presentation/providers/category_request_provider.dart';
import 'components/menu_tile.dart';

// Sidebar Menu Widget
class SidebarMenu extends ConsumerWidget {
  const SidebarMenu({super.key});

  void _handleNavigation(BuildContext context, String routeName) {
    context.goNamed(routeName);
    // Close sidebar on small screens after navigation
    if (MediaQuery.of(context).size.width < 900) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Current path
    final currentLocation = GoRouterState.of(context).uri.path;

    return Container(
      width: 250,
      color: AppColors.sidebarBackground,
      child: Column(
        children: [
          // Logo Area
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSizes.xl,
              horizontal: AppSizes.lg,
            ),
            child: Row(
              children: [
                Image.asset(
                  "assets/images/app_logo.webp",
                  width: 35,
                  height: 35,
                ),
                const SizedBox(width: AppSizes.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SERVIKO',
                      style: AppTextStyles.h3.copyWith(
                        color: Colors.white,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ADMIN CONSOLE',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white54,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.md),

          // Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              children: [
                // Dashboard Menu Item
                MenuTile(
                  icon: Icons.dashboard_outlined,
                  title: 'Dashboard',
                  isActive: currentLocation.startsWith('/dashboard'),
                  onTap: () => _handleNavigation(context, 'dashboard'),
                ),

                // Providers Menu Item
                MenuTile(
                  icon: Icons.people_outline,
                  title: 'Providers',
                  isActive: currentLocation.startsWith('/providers'),
                  onTap: () => _handleNavigation(context, 'providers'),
                ),

                // Categories Menu Item
                MenuTile(
                  icon: Icons.category_outlined,
                  title: 'Categories',
                  isActive: currentLocation.startsWith('/categories'),
                  onTap: () => _handleNavigation(context, 'categories'),
                ),

                // Category Requests Menu Item
                Consumer(
                  builder: (context, ref, child) {
                    final countsAsync = ref.watch(
                      categoryRequestCountsProvider,
                    );
                    final counts = countsAsync.value;
                    final pendingCount =
                        counts?[CategoryRequestStatus.pending] ?? 0;

                    return MenuTile(
                      icon: Icons.assignment_outlined,
                      title: 'Category Requests',
                      isActive: currentLocation.startsWith(
                        '/category-requests',
                      ),
                      onTap: () =>
                          _handleNavigation(context, 'category-requests'),
                      badgeCount: pendingCount > 0 ? pendingCount : null,
                    );
                  },
                ),
              ],
            ),
          ),

          // Admin Profile Area
          Container(
            padding: const EdgeInsets.all(AppSizes.md),
            margin: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(10),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withAlpha(10),
                  child: const Icon(Icons.person, color: AppColors.primary),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ref.watch(isDemoModeProvider)
                            ? 'Demo Visitor'
                            : 'Serviko Admin',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        ref.watch(authProvider).demoEmail ?? 'Demo Session',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.white54,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Logout Button
                LogoutButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
