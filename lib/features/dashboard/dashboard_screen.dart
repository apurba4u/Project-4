// dashboard_screen.dart
// App er core Bento Grid style Home Screen.
// Dynamic Greets, Spent-Budget progress, Calories burn metrices, animated quick water buttons, recent activity logs ekhane central.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_typography.dart';
import '../../core/animations/slide_animation.dart';
import '../../core/animations/staggered_animation.dart';
import '../../core/animations/scale_tap_animation.dart';
import '../../core/widgets/shimmer_loading.dart';

import '../auth/providers/auth_provider.dart';
import '../expenses/providers/expense_provider.dart';
import '../fitness/providers/fitness_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  // --- Dynamic Greeting generator based on current hour ---
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good morning";
    if (hour < 17) return "Good afternoon";
    return "Good evening";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Listen to providers
    final authState = ref.watch(authControllerProvider);
    final expenseState = ref.watch(expenseControllerProvider);
    final fitnessState = ref.watch(fitnessControllerProvider);

    final userProfile = authState.userProfile;
    final name = userProfile?.fullName ?? "FitCache User";
    
    // Loading State Fallback
    if (expenseState.isLoading || fitnessState.isLoading) {
      return Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.marginMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const ShimmerLoader(width: 180, height: 28),
              const SizedBox(height: 8),
              const ShimmerLoader(width: 120, height: 16),
              const SizedBox(height: AppSpacing.lg),
              Expanded(child: ShimmerLoader.bentoMetrics()),
            ],
          ),
        ),
      );
    }

    // Calculations
    final double monthlySpent = expenseState.monthlySpent;
    const double budgetLimit = 15000.0; // Mock budget limit
    final double budgetRatio = (monthlySpent / budgetLimit).clamp(0.0, 1.0);

    final int waterDrank = fitnessState.totalWaterToday;
    final int waterTarget = userProfile?.dailyWaterTargetMl ?? 3000;
    final double waterRatio = (waterDrank / waterTarget).clamp(0.0, 1.0);

    final int caloriesBurned = fitnessState.totalCaloriesToday;

    final int activeDays = fitnessState.weeklyActiveDaysCount;
    final int weeklyTarget = userProfile?.weeklyWorkoutTargetDays ?? 5;
    
    final recentList = expenseState.expenses.take(3).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.marginMobile,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Welcome Greetings Section ---
            SlideAnimation(
              direction: SlideDirection.topToBottom,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${_getGreeting()},",
                        style: AppTypography.bodyLg(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ).copyWith(height: 1.2),
                      ),
                      Text(
                        name,
                        style: AppTypography.headlineLg(
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ).copyWith(fontWeight: FontWeight.w800, height: 1.2),
                      ),
                    ],
                  ),
                  // User Avatar
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.emeraldPrimary,
                        width: 2.0,
                      ),
                      image: DecorationImage(
                        image: NetworkImage(
                          userProfile?.avatarUrl ?? 
                          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // --- Bento Grid Container ---
            LayoutBuilder(
              builder: (context, constraints) {
                final double cardWidth = (constraints.maxWidth - AppSpacing.gutter) / 2;
                
                return Column(
                  children: [
                    // ROW 1: Monthly Spent (Double Width or large card)
                    _buildSpentBentoCard(
                      context: context,
                      monthlySpent: monthlySpent,
                      budgetLimit: budgetLimit,
                      ratio: budgetRatio,
                      isDark: isDark,
                    ),
                    const SizedBox(height: AppSpacing.gutter),
                    
                    // ROW 2: Dual Grid columns
                    Row(
                      children: [
                        // Col 1: Water Intake
                        _buildWaterBentoCard(
                          width: cardWidth,
                          drank: waterDrank,
                          target: waterTarget,
                          ratio: waterRatio,
                          isDark: isDark,
                          ref: ref,
                        ),
                        const SizedBox(width: AppSpacing.gutter),
                        // Col 2: Calorie Burn & Workout Streak
                        Column(
                          children: [
                            _buildCalorieBentoCard(
                              width: cardWidth,
                              burned: caloriesBurned,
                              isDark: isDark,
                              context: context,
                            ),
                            const SizedBox(height: AppSpacing.gutter),
                            _buildStreakBentoCard(
                              width: cardWidth,
                              active: activeDays,
                              target: weeklyTarget,
                              isDark: isDark,
                              context: context,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),

            // --- Recent Activity Section ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Recent Transactions",
                  style: AppTypography.headlineMd(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ).copyWith(fontSize: 20),
                ),
                ScaleTapAnimation(
                  onTap: () => context.go('/expenses'),
                  child: Text(
                    "See All",
                    style: AppTypography.labelLg(color: AppColors.emeraldPrimary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            
            // Recent Ledger list items
            if (recentList.isEmpty)
              Container(
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
                  borderRadius: AppRadius.lgBorder,
                ),
                child: Text(
                  "No expense logs found yet.",
                  style: AppTypography.bodyMd(
                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recentList.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final expense = recentList[index];
                  return StaggeredAnimation(
                    index: index,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm + 4.0),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        border: Border.all(
                          color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                        ),
                        borderRadius: AppRadius.lgBorder,
                        boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.emeraldPrimary.withOpacity(0.1),
                              borderRadius: AppRadius.mdBorder,
                            ),
                            child: const Icon(
                              Icons.payments_rounded,
                              color: AppColors.emeraldPrimary,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  expense.title,
                                  style: AppTypography.labelLg(
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                                Text(
                                  expense.category,
                                  style: AppTypography.labelSm(
                                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "৳${expense.amount.toStringAsFixed(0)}",
                            style: AppTypography.labelLg(
                              color: AppColors.emeraldPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  // --- Spent Bento Box ---
  Widget _buildSpentBentoCard({
    required BuildContext context,
    required double monthlySpent,
    required double budgetLimit,
    required double ratio,
    required bool isDark,
  }) {
    return SlideAnimation(
      direction: SlideDirection.bottomToTop,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
          borderRadius: AppRadius.lgBorder,
          boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Monthly Spend Budget",
                  style: AppTypography.labelLg(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              "৳${monthlySpent.toStringAsFixed(0)}",
              style: AppTypography.headlineLg(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ).copyWith(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: AppRadius.pillBorder,
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                color: ratio > 0.9 ? AppColors.error : AppColors.emeraldPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${(ratio * 100).toStringAsFixed(0)}% of monthly budget spent",
                  style: AppTypography.labelSm(
                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                  ),
                ),
                Text(
                  "Limit: ৳${budgetLimit.toStringAsFixed(0)}",
                  style: AppTypography.labelSm(
                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- Water Bento Box ---
  Widget _buildWaterBentoCard({
    required double width,
    required int drank,
    required int target,
    required double ratio,
    required bool isDark,
    required WidgetRef ref,
  }) {
    return SlideAnimation(
      direction: SlideDirection.bottomToTop,
      delay: const Duration(milliseconds: 100),
      child: Container(
        width: width,
        height: 196,
        padding: const EdgeInsets.all(AppSpacing.sm + 4.0),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
          borderRadius: AppRadius.lgBorder,
          boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Water Log",
                  style: AppTypography.labelLg(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const Icon(Icons.water_drop_rounded, color: Colors.blue, size: 20),
              ],
            ),
            // Middle progress representation
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 8,
                      backgroundColor: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                      color: Colors.blue.shade400,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${drank}ml",
                        style: AppTypography.labelLg(
                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                        ).copyWith(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        "Target: ${target}ml",
                        style: AppTypography.labelSm(
                          color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                        ).copyWith(fontSize: 8),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Quick "+250ml" Button with Scale Click feedback
            ScaleTapAnimation(
              onTap: () {
                ref.read(fitnessControllerProvider.notifier).addWaterIntake(250);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.12),
                  borderRadius: AppRadius.baseBorder,
                ),
                alignment: Alignment.center,
                child: Text(
                  "+ 250ml",
                  style: AppTypography.labelLg(color: Colors.blue.shade600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Calories Bento Box ---
  Widget _buildCalorieBentoCard({
    required double width,
    required int burned,
    required bool isDark,
    required BuildContext context,
  }) {
    return SlideAnimation(
      direction: SlideDirection.bottomToTop,
      delay: const Duration(milliseconds: 150),
      child: Container(
        width: width,
        height: 88,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
          borderRadius: AppRadius.lgBorder,
          boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 18),
                const SizedBox(width: 4),
                Text(
                  "Today's Burn",
                  style: AppTypography.labelSm(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "$burned Kcal",
              style: AppTypography.labelLg(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ).copyWith(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  // --- Workout Streak Bento Box ---
  Widget _buildStreakBentoCard({
    required double width,
    required int active,
    required int target,
    required bool isDark,
    required BuildContext context,
  }) {
    return SlideAnimation(
      direction: SlideDirection.bottomToTop,
      delay: const Duration(milliseconds: 200),
      child: Container(
        width: width,
        height: 92,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
          borderRadius: AppRadius.lgBorder,
          boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                const Icon(Icons.bolt_rounded, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text(
                  "Workout Streak",
                  style: AppTypography.labelSm(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "$active of $target days",
              style: AppTypography.labelLg(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ).copyWith(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Row(
              children: List.generate(7, (index) {
                final isDone = index < active;
                return Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone 
                        ? AppColors.emeraldPrimary 
                        : (isDark ? AppColors.darkOutline : AppColors.lightOutline),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
