import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviko_admin/core/config/demo_config.dart';
import 'package:serviko_admin/core/constants/app_colors.dart';
import 'package:serviko_admin/core/constants/app_sizes.dart';
import 'package:serviko_admin/core/theme/text_styles.dart';
import 'package:serviko_admin/core/widgets/custom_checkbox.dart';
import 'package:serviko_admin/core/widgets/custom_text_field.dart';
import 'package:serviko_admin/features/auth/presentation/providers/auth_provider.dart';

// Admin Login Form Widget
class AdminLoginForm extends ConsumerStatefulWidget {
  const AdminLoginForm({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  ConsumerState<AdminLoginForm> createState() => _AdminLoginFormState();
}

class _AdminLoginFormState extends ConsumerState<AdminLoginForm> {
  late final GlobalKey<FormState> _formKey;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;

  @override
  void initState() {
    super.initState();
    _formKey = GlobalKey<FormState>();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  // Fill demo credentials
  void _fillDemoCredentials() {
    FocusScope.of(context).unfocus();
    _emailController.text = DemoConfig.demoEmail;
    _passwordController.text = DemoConfig.demoPassword;
    ref.read(authProvider.notifier).clearMessages();
    _formKey.currentState?.validate();
  }

  // Handle Login Button
  void _handleLogin() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      ref
          .read(authProvider.notifier)
          .login(_emailController.text.trim(), _passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Container(
      color: AppColors.background,
      constraints: BoxConstraints(
        minHeight: widget.isDesktop ? MediaQuery.of(context).size.height : 0,
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.isDesktop ? AppSizes.xxl * 1.5 : AppSizes.lg,
            vertical: AppSizes.xxl,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: widget.isDesktop ? AppSizes.xxl : AppSizes.lg,
                  ),

                  // Form Header
                  Text('Admin Sign In', style: AppTextStyles.h1),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    'Serviko Operations Dashboard',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(
                    height: widget.isDesktop ? AppSizes.xl : AppSizes.lg,
                  ),

                  // Inline Error or Session Notice
                  if (authState.error != null || authState.notice != null) ...[
                    _StatusBanner(
                      message: authState.error ?? authState.notice!,
                      isError: authState.error != null,
                    ),
                    const SizedBox(height: AppSizes.md),
                  ],

                  // Email Input
                  CustomTextField(
                    key: const Key('login_email_field'),
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    labelText: 'Email Address',
                    hintText: 'Enter your email',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) =>
                        ref.read(authProvider.notifier).clearMessages(),
                    onfieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      size: 20,
                      color: AppColors.textHint,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(value.trim())) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.lg),

                  // Password Input
                  CustomTextField(
                    key: const Key('login_password_field'),
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) =>
                        ref.read(authProvider.notifier).clearMessages(),
                    onfieldSubmitted: (_) =>
                        authState.isLoading ? null : _handleLogin(),
                    prefixIcon: const Icon(
                      Icons.lock_outline,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Password is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSizes.md),

                  // Remember Me & Forgot Password Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomCheckbox(
                        label: 'Remember me',
                        initialValue: authState.rememberMe,
                        onChanged: (val) => ref
                            .read(authProvider.notifier)
                            .setRememberMe(val),
                      ),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Click "Fill Demo Credentials" to populate the demo login.',
                              ),
                            ),
                          );
                        },
                        child: const Text('Forgot password?'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.lg),

                  // Fill Demo Credentials Button
                  OutlinedButton.icon(
                    key: const Key('fill_demo_credentials_button'),
                    onPressed: authState.isLoading
                        ? null
                        : _fillDemoCredentials,
                    icon: const Icon(Icons.key_outlined, size: 18),
                    label: const Text('Fill Demo Credentials'),
                  ),
                  const SizedBox(height: AppSizes.md),

                  // Login Button
                  ElevatedButton(
                    key: const Key('sign_in_demo_button'),
                    onPressed: authState.isLoading ? null : _handleLogin,
                    child: authState.isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Sign In to Demo'),
                  ),
                  const SizedBox(height: AppSizes.xl),

                  // Footer Notice
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Flexible(
                        child: Text(
                          DemoConfig.demoEnvironmentNotice,
                          style: AppTextStyles.caption,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final String message;
  final bool isError;

  const _StatusBanner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppColors.error : AppColors.warning;
    return Container(
      padding: const EdgeInsets.all(AppSizes.sm + AppSizes.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.schedule_outlined,
            size: 18,
            color: color,
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
