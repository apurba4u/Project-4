// signup_screen.dart
// User Registration Screen. Reusable Custom text fields apply kora.
// Strict password requirements (1 upper, 1 special, 1 number) and responsive premium card layout.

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

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- Strict Password Criteria Verification ---
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Please enter a password";
    if (value.length < 8) return "Password must be at least 8 characters long";
    
    final upperRegex = RegExp(r'[A-Z]');
    final numberRegex = RegExp(r'[0-9]');
    final specialRegex = RegExp(r'[!@#\$&*~]');
    
    if (!upperRegex.hasMatch(value)) return "Include at least 1 uppercase letter";
    if (!numberRegex.hasMatch(value)) return "Include at least 1 number";
    if (!specialRegex.hasMatch(value)) return "Include at least 1 special character (!@#\$&*~)";
    
    return null;
  }

  // --- Regex validation for email ---
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return "Please enter your email";
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value.trim())) return "Enter a valid email address";
    return null;
  }

  // --- Registration handler ---
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final fullName = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    await ref.read(authControllerProvider.notifier).signUp(email, password, fullName);
  }

  Widget _buildCriteriaItem(String label, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.emeraldPrimary, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.labelSm(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? Colors.white : Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Row(
          children: [
            // --- Form Container ---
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
                                      Icons.lock_open_rounded,
                                      color: AppColors.emeraldPrimary,
                                      size: 30,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                "Create Account",
                                textAlign: TextAlign.center,
                                style: AppTypography.headlineMd(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ).copyWith(fontWeight: FontWeight.w800, fontSize: 26),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                "Join FitCache to begin your smart fintech healthy journey.",
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMd(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // Name Input
                              FadeAnimation(
                                delay: const Duration(milliseconds: 50),
                                child: CustomTextField(
                                  labelText: "Full Name",
                                  placeholder: "Suleman Ahmed",
                                  controller: _nameController,
                                  validator: (v) => v != null && v.trim().isNotEmpty ? null : "Please enter your name",
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),

                              // Email Input
                              FadeAnimation(
                                delay: const Duration(milliseconds: 150),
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
                                delay: const Duration(milliseconds: 250),
                                child: PasswordField(
                                  labelText: "Password",
                                  placeholder: "At least 8 characters",
                                  controller: _passwordController,
                                  validator: _validatePassword,
                                  textInputAction: TextInputAction.done,
                                ),
                              ),
                              const SizedBox(height: 10),

                              // Real-time helper guide
                              FadeAnimation(
                                delay: const Duration(milliseconds: 300),
                                child: Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkBg : Colors.grey.withOpacity(0.04),
                                    borderRadius: AppRadius.baseBorder,
                                    border: Border.all(
                                      color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Password requirements:",
                                        style: AppTypography.labelSm(
                                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                        ).copyWith(fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 6),
                                      _buildCriteriaItem("At least 8 characters", isDark),
                                      _buildCriteriaItem("At least 1 uppercase letter", isDark),
                                      _buildCriteriaItem("At least 1 number", isDark),
                                      _buildCriteriaItem("At least 1 special character (!@#\$&*~)", isDark),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // Submit Button
                              FadeAnimation(
                                delay: const Duration(milliseconds: 350),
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
                                                "Register",
                                                style: AppTypography.labelLg(color: Colors.white),
                                              ),
                                              const SizedBox(width: AppSpacing.xs),
                                              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                                            ],
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),

                              // Return to login link
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Already registered?",
                                    style: AppTypography.bodyMd(
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  ScaleTapAnimation(
                                    onTap: () => context.pop(),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Text(
                                        "Log In",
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

            // --- Hero Banner (Desktop View Side panel) ---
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
                          "Step into wellness.",
                          style: AppTypography.headlineLg(color: Colors.white).copyWith(fontSize: 40),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          "Set targets, build logs, and keep your daily dynamic budget perfectly balanced.",
                          style: AppTypography.bodyLg(color: Colors.white.withOpacity(0.85)),
                        ),
                      ],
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
