// fitness_screen.dart
// App er core physical tracking logs panel.
// Step goals circle, fluid-filling water bottles, quick-water multipliers (+500, +1000ml), abong workouts logging bottom-sheets active.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_typography.dart';
import '../../core/animations/staggered_animation.dart';
import '../../core/animations/scale_tap_animation.dart';
import '../../core/widgets/custom_text_field.dart';
import '../auth/providers/auth_provider.dart';
import 'providers/fitness_provider.dart';

class FitnessScreen extends ConsumerStatefulWidget {
  const FitnessScreen({super.key});

  @override
  ConsumerState<FitnessScreen> createState() => _FitnessScreenState();
}

class _FitnessScreenState extends ConsumerState<FitnessScreen> {
  
  void _showAddWorkoutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddWorkoutSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final authState = ref.watch(authControllerProvider);
    final fitnessState = ref.watch(fitnessControllerProvider);
    
    final userProfile = authState.userProfile;
    final waterTarget = userProfile?.dailyWaterTargetMl ?? 3000;
    final waterDrank = fitnessState.totalWaterToday;
    final waterRatio = (waterDrank / waterTarget).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: const Text("FitCache Health"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(fitnessControllerProvider.notifier).fetchFitnessData(),
          ),
        ],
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
            // --- Steps and Calorie Progress rings (Row) ---
            Row(
              children: [
                // Steps tracker
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm + 4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
                      borderRadius: AppRadius.lgBorder,
                      boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Active Steps", style: AppTypography.labelLg(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                            const Icon(Icons.directions_walk_rounded, color: Colors.orange, size: 20),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            const SizedBox(
                              width: 80,
                              height: 80,
                              child: CircularProgressIndicator(
                                value: 0.65, // Mock steps ratio (6500 of 10000 steps)
                                strokeWidth: 8,
                                color: Colors.orange,
                                backgroundColor: Color(0x1FFE6C00),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("6,520", style: AppTypography.labelLg(color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary).copyWith(fontSize: 14, fontWeight: FontWeight.w800)),
                                Text("of 10k", style: AppTypography.labelSm(color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary).copyWith(fontSize: 9)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.gutter),

                // Calories ring
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm + 4),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
                      borderRadius: AppRadius.lgBorder,
                      boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Energy Burn", style: AppTypography.labelLg(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                            const Icon(Icons.local_fire_department_rounded, color: AppColors.emeraldPrimary, size: 20),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 80,
                              height: 80,
                              child: CircularProgressIndicator(
                                value: (fitnessState.totalCaloriesToday / 800).clamp(0.0, 1.0), // mock daily target 800 kcal
                                strokeWidth: 8,
                                color: AppColors.emeraldPrimary,
                                backgroundColor: AppColors.emeraldPrimary.withOpacity(0.1),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("${fitnessState.totalCaloriesToday}", style: AppTypography.labelLg(color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary).copyWith(fontSize: 14, fontWeight: FontWeight.w800)),
                                Text("of 800", style: AppTypography.labelSm(color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary).copyWith(fontSize: 9)),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // --- Animated Liquid Filling Water Bottle ---
            Container(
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Hydration Tracker", style: AppTypography.labelLg(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                          const SizedBox(height: 2),
                          Text(
                            "$waterDrank / $waterTarget ml",
                            style: AppTypography.headlineMd(color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary).copyWith(fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const Icon(Icons.water_drop_rounded, color: Colors.blue, size: 28),
                    ],
                  ),
                  const SizedBox(height: 18),
                  
                  // Water fluid level capsule
                  ClipRRect(
                    borderRadius: AppRadius.pillBorder,
                    child: Container(
                      height: 24,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                      ),
                      child: Stack(
                        children: [
                          FractionallySizedBox(
                            widthFactor: waterRatio,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.blue.shade300, Colors.blue.shade600],
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: Text(
                              "${(waterRatio * 100).toStringAsFixed(0)}% Hydrated",
                              style: AppTypography.labelSm(color: waterRatio > 0.5 ? Colors.white : (isDark ? Colors.white : Colors.black)).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Quick drink action triggers
                  Row(
                    children: [
                      Expanded(child: _buildWaterButton(ref, 250, "+250ml")),
                      const SizedBox(width: 8),
                      Expanded(child: _buildWaterButton(ref, 500, "+500ml")),
                      const SizedBox(width: 8),
                      Expanded(child: _buildWaterButton(ref, 1000, "+1L")),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // --- Recent Workout Logs Timeline ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Workouts Timeline",
                  style: AppTypography.headlineMd(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ).copyWith(fontSize: 20),
                ),
                ScaleTapAnimation(
                  onTap: () => _showAddWorkoutSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.emeraldPrimary.withOpacity(0.12),
                      borderRadius: AppRadius.baseBorder,
                    ),
                    child: Text(
                      "+ Log",
                      style: AppTypography.labelLg(color: AppColors.emeraldPrimary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            if (fitnessState.workouts.isEmpty)
              Container(
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
                  borderRadius: AppRadius.lgBorder,
                ),
                child: Text(
                  "No workout sessions logged today.",
                  style: AppTypography.bodyMd(
                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: fitnessState.workouts.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final workout = fitnessState.workouts[index];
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
                              color: Colors.orange.withOpacity(0.12),
                              borderRadius: AppRadius.mdBorder,
                            ),
                            child: const Icon(
                              Icons.fitness_center_rounded,
                              color: Colors.orange,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  workout.workoutName,
                                  style: AppTypography.labelLg(
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                                Text(
                                  "${workout.duration} minutes active",
                                  style: AppTypography.labelSm(
                                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "-${workout.caloriesBurned} Kcal",
                            style: AppTypography.labelLg(
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterButton(WidgetRef ref, int ml, String label) {
    return ScaleTapAnimation(
      onTap: () {
        ref.read(fitnessControllerProvider.notifier).addWaterIntake(ml);
      },
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue.withOpacity(0.3)),
          borderRadius: AppRadius.baseBorder,
          color: Colors.blue.withOpacity(0.04),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.labelLg(color: Colors.blue.shade500).copyWith(fontSize: 12),
        ),
      ),
    );
  }
}

// ==========================================
// WORKOUT LOG BOTTOM SHEET FORM
// ==========================================

class AddWorkoutSheet extends ConsumerStatefulWidget {
  const AddWorkoutSheet({super.key});

  @override
  ConsumerState<AddWorkoutSheet> createState() => _AddWorkoutSheetState();
}

class _AddWorkoutSheetState extends ConsumerState<AddWorkoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    
    final name = _nameController.text.trim();
    final duration = int.parse(_durationController.text.trim());
    final calories = int.parse(_caloriesController.text.trim());

    ref.read(fitnessControllerProvider.notifier).addWorkout(name, calories, duration);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        border: Border.all(
          color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
        ),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.marginMobile,
        right: AppSpacing.marginMobile,
        top: AppSpacing.md,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.md,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Log Workout Session",
                  style: AppTypography.headlineMd(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ).copyWith(fontSize: 20),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),

            // Workout Name
            CustomTextField(
              labelText: "Activity Reference",
              placeholder: "e.g. Cardiorespiratory Running",
              controller: _nameController,
              validator: (v) => v != null && v.trim().isNotEmpty ? null : "Workout name required",
            ),
            const SizedBox(height: AppSpacing.md),

            // Duration
            CustomTextField(
              labelText: "Duration (minutes)",
              placeholder: "e.g. 45",
              controller: _durationController,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return "Duration required";
                if (int.tryParse(v) == null) return "Enter a valid integer";
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Calories Burned
            CustomTextField(
              labelText: "Calories Burned (Kcal)",
              placeholder: "e.g. 350",
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return "Calories required";
                if (int.tryParse(v) == null) return "Enter a valid integer";
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),

            // Submit Button
            ScaleTapAnimation(
              onTap: _submit,
              child: Container(
                height: 54,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                  ),
                  borderRadius: AppRadius.pillBorder,
                ),
                alignment: Alignment.center,
                child: Text(
                  "Log Session",
                  style: AppTypography.labelLg(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
