// login_screen.dart
// App er core Login view. Premium responsive structure follow kore.
// Keyboard safe layout, card style alignment abong social auth elements bad deya hoyeche.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_shadows.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/animations/fade_animation.dart';
import '../../../core/animations/slide_animation.dart';
import '../../../core/animations/scale_tap_animation.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/password_field.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- Regex validation for email ---
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return "Please enter your email";
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return "Enter a valid email address";
    return null;
  }

  // --- Submit handler ---
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    await ref.read(authControllerProvider.notifier).login(email, password);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 800;
    
    final authState = ref.watch(authControllerProvider);

    // --- Show Error Alert on failure ---
    if (authState.status == AuthStatus.error && authState.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(authState.errorMessage!)),
              ],
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.baseBorder),
            duration: const Duration(seconds: 4),
          ),
        );
      });
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Row(
          children: [
            // --- Hero Visual Section (Desktop Only) ---
            if (isDesktop)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(AppSpacing.md),
                  decoration: const BoxDecoration(
                    borderRadius: AppRadius.xlBorder,
                    image: DecorationImage(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&q=80&w=800',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.xlBorder,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.emeraldDark.withOpacity(0.85),
                        ],
                      ),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Master your momentum.",
                          style: AppTypography.headlineLg(color: Colors.white).copyWith(fontSize: 40),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          "The unified command center for your physical health and fiscal wealth.",
                          style: AppTypography.bodyLg(color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // --- Login Form Container ---
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.marginMobile),
                  child: Center(
                    child: SlideAnimation(
                      direction: SlideDirection.bottomToTop,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 420),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          border: Border.all(
                            color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                            width: 1,
                          ),
                          borderRadius: AppRadius.xlBorder,
                          boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
                        ),
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Brand Identity Header
                              Center(
                                child: SlideAnimation(
                                  direction: SlideDirection.topToBottom,
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldPrimary.withOpacity(0.12),
                                      borderRadius: AppRadius.lgBorder,
                                    ),
                                    child: const Icon(
                                      Icons.analytics_rounded,
                                      color: AppColors.emeraldPrimary,
                                      size: 32,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                "Welcome Back",
                                textAlign: TextAlign.center,
                                style: AppTypography.headlineMd(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ).copyWith(fontWeight: FontWeight.w800, fontSize: 26),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                "Enter your credentials to access your dashboard.",
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMd(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xl),

                              // Email Input
                              FadeAnimation(
                                delay: const Duration(milliseconds: 100),
                                child: CustomTextField(
                                  labelText: "Email Address",
                                  placeholder: "name@example.com",
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: _validateEmail,
                                  prefixIcon: Icon(
                                    Icons.email_outlined,
                                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),

                              // Password Input
                              FadeAnimation(
                                delay: const Duration(milliseconds: 200),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    PasswordField(
                                      labelText: "Password",
                                      controller: _passwordController,
                                      validator: (v) => v != null && v.trim().isNotEmpty ? null : "Password required",
                                    ),
                                    const SizedBox(height: 8),
                                    ScaleTapAnimation(
                                      onTap: () => context.push('/forgot-password'),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                        child: Text(
                                          "Forgot Password?",
                                          style: AppTypography.labelSm(color: AppColors.emeraldPrimary).copyWith(fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // Submit CTA Button
                              FadeAnimation(
                                delay: const Duration(milliseconds: 300),
                                child: ScaleTapAnimation(
                                  onTap: authState.status == AuthStatus.loading ? null : _submit,
                                  child: Container(
                                    height: 54,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: AppRadius.pillBorder,
                                      boxShadow: [isDark ? AppShadows.darkButton : AppShadows.lightButton],
                                    ),
                                    alignment: Alignment.center,
                                    child: authState.status == AuthStatus.loading
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                "Sign In",
                                                style: AppTypography.labelLg(color: Colors.white),
                                              ),
                                              const SizedBox(width: AppSpacing.xs),
                                              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                                            ],
                                          ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: AppSpacing.xl),
                              
                              // Sign Up Link
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Don't have an account?",
                                    style: AppTypography.bodyMd(
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  ScaleTapAnimation(
                                    onTap: () => context.push('/signup'),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Text(
                                        "Sign up free",
                                        style: AppTypography.labelLg(color: AppColors.emeraldPrimary).copyWith(fontWeight: FontWeight.w700),
                                      ),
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
