import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviko_admin/core/constants/app_colors.dart';
import 'package:serviko_admin/core/widgets/demo_mode_banner.dart';
import 'package:serviko_admin/features/auth/presentation/providers/auth_provider.dart';
import 'package:serviko_admin/features/dashboard/presentation/widgets/sidebar_menu.dart';
import 'package:serviko_admin/features/dashboard/presentation/widgets/top_header.dart';

class DashboardLayout extends ConsumerWidget {
  const DashboardLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final isDemoMode = ref.watch(isDemoModeProvider);

    final currentLocation = GoRouterState.of(context).uri.path;
    String pageTitle = 'Dashboard';
    if (currentLocation.startsWith('/providers')) {
      pageTitle = 'Providers';
    } else if (currentLocation.startsWith('/categories')) {
      pageTitle = 'Categories';
    } else if (currentLocation.startsWith('/category-requests')) {
      pageTitle = 'Category Requests';
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Row(
        children: [
          if (isDesktop) const SidebarMenu(),
          Expanded(
            child: Column(
              children: [
                TopHeader(isDesktop: isDesktop, title: pageTitle),
                if (isDemoMode) const DemoModeBanner(),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
      drawer: isDesktop ? null : const Drawer(child: SidebarMenu()),
    );
  }
}
