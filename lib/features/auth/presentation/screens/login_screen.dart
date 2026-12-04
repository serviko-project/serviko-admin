import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviko_admin/core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/admin_branding_side.dart';
import '../widgets/admin_login_form.dart';

// Admin Login Screen
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 900;

    ref.listen<AuthState>(authProvider, (previous, state) {
      if (previous?.isDemoAuthenticated != true && state.isDemoAuthenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signed in to Portfolio Demo.'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.sidebarBackground,
      body: isDesktop
          ? const Row(
              children: [
                Expanded(flex: 5, child: AdminBrandingSide(isDesktop: true)),
                Expanded(flex: 4, child: AdminLoginForm(isDesktop: true)),
              ],
            )
          : const SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminBrandingSide(isDesktop: false),
                  AdminLoginForm(isDesktop: false),
                ],
              ),
            ),
    );
  }
}
