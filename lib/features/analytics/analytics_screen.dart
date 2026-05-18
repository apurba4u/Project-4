// analytics_screen.dart
// App er core charts visualization panel.
// fl_chart package connection, Weekly Calorie Burn bars, Financial distribution progress, and AI smart recommendation cards.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_typography.dart';
import '../../core/animations/slide_animation.dart';

import '../expenses/providers/expense_provider.dart';
import '../fitness/providers/fitness_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final expenseState = ref.watch(expenseControllerProvider);
    final fitnessState = ref.watch(fitnessControllerProvider);

    // Grouping expenses by category for visualization
    final Map<String, double> categorySums = {};
    for (final exp in expenseState.expenses) {
      categorySums[exp.category] = (categorySums[exp.category] ?? 0.0) + exp.amount;
    }
    
    final totalSpent = expenseState.totalSpent;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: const Text("FitCache Analytics"),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.marginMobile,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- AI Health & Wealth Smart Advice ---
            SlideAnimation(
              direction: SlideDirection.topToBottom,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.emeraldSoftBg,
                  borderRadius: AppRadius.lgBorder,
                  border: Border.all(color: AppColors.emeraldPrimary.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.psychology_rounded, color: AppColors.emeraldPrimary, size: 30),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Smart Wealth & Health Advice",
                            style: AppTypography.labelLg(color: AppColors.emeraldDark).copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Great balance today! Your fitness streaks are on track and your category spend is optimized. Try reducing Food outlays slightly to hit your savings goals.",
                            style: AppTypography.labelSm(color: AppColors.emeraldDark.withOpacity(0.85)).copyWith(height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // --- Chart 1: Weekly Calorie Burn Stats ---
            SlideAnimation(
              direction: SlideDirection.bottomToTop,
              delay: const Duration(milliseconds: 100),
              child: Container(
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
                    Text(
                      "Weekly Burn Analytics",
                      style: AppTypography.labelLg(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // fl_chart BarChart widget
                    SizedBox(
                      height: 180,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 1000,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (double value, TitleMeta meta) {
                                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                                  final text = days[value.toInt().clamp(0, 6)];
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    space: 4,
                                    child: Text(
                                      text,
                                      style: AppTypography.labelSm(
                                        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                      ).copyWith(fontSize: 9),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: [
                            _buildBarGroup(0, 320, isDark),
                            _buildBarGroup(1, 450, isDark),
                            _buildBarGroup(2, 600, isDark),
                            _buildBarGroup(3, 200, isDark),
                            _buildBarGroup(4, 550, isDark),
                            _buildBarGroup(5, fitnessState.totalCaloriesToday.toDouble(), isDark), // today
                            _buildBarGroup(6, 400, isDark),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // --- Chart 2: Spend Category Breakdown ---
            SlideAnimation(
              direction: SlideDirection.bottomToTop,
              delay: const Duration(milliseconds: 200),
              child: Container(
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
                    Text(
                      "Spending Distribution Breakdown",
                      style: AppTypography.labelLg(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    
                    if (categorySums.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24.0),
                          child: Text(
                            "Log transactions to view spend distribution.",
                            style: AppTypography.bodyMd(
                              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: categorySums.length,
                        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm + 4.0),
                        itemBuilder: (context, index) {
                          final category = categorySums.keys.elementAt(index);
                          final amount = categorySums[category]!;
                          final ratio = totalSpent > 0 ? (amount / totalSpent) : 0.0;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    category,
                                    style: AppTypography.labelLg(
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                    ).copyWith(fontSize: 13),
                                  ),
                                  Text(
                                    "৳${amount.toStringAsFixed(0)} (${(ratio * 100).toStringAsFixed(0)}%)",
                                    style: AppTypography.labelSm(
                                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: AppRadius.pillBorder,
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 8,
                                  backgroundColor: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                                  color: AppColors.emeraldPrimary,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y, bool isDark) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: x == 5 ? AppColors.emeraldPrimary : (isDark ? Colors.orange.withOpacity(0.5) : Colors.orange.withOpacity(0.7)),
          width: 14,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 1000,
            color: isDark ? const Color(0xFF232D4B) : const Color(0xFFE2E8F0),
          ),
        ),
      ],
    );
  }
}
