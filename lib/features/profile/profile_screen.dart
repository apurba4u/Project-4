// profile_screen.dart
// App er core user profile and goal settings configuration panel.
// Upgraded to premium white theme, detailed profile inputs, Supabase storage avatar upload, and clean settings tiles.

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_typography.dart';
import '../../core/animations/slide_animation.dart';
import '../../core/animations/scale_tap_animation.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/providers/theme_provider.dart';

import '../auth/providers/auth_provider.dart';
import '../expenses/providers/expense_provider.dart';
import '../fitness/providers/fitness_provider.dart';
import '../../services/database/supabase_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  // --- Pick and Upload Profile Avatar to Supabase Storage ---
  Future<void> _pickAndUploadImage(BuildContext context, WidgetRef ref) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80, // High compression before upload to speed up transfers
      );
      if (image == null) return;

      // Show upload indicator
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              SizedBox(width: 12),
              Text("Uploading profile avatar..."),
            ],
          ),
          backgroundColor: AppColors.emeraldPrimary,
          duration: Duration(seconds: 2),
        ),
      );

      final bytes = await image.readAsBytes();
      final ext = image.path.split('.').last.toLowerCase();
      
      final publicUrl = await ref.read(authControllerProvider.notifier).uploadAvatar(bytes, ext);
      
      if (context.mounted && publicUrl != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile picture synced successfully!"),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to upload image: $e"),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // --- Show Goal & Profile Details Editor Dialog ---
  void _showProfileEditor(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ProfileEditorSheet(),
    );
  }

  // --- Show Account Information Dialog ---
  void _showAccountInfo(BuildContext context, WidgetRef ref) {
    final user = ref.read(authControllerProvider).userProfile;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
        title: Text(
          "Account Details",
          style: AppTypography.headlineMd(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ).copyWith(fontSize: 20),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow("UID", user?.id ?? "N/A", isDark),
            const SizedBox(height: 8),
            _buildDetailRow("Display Name", user?.fullName ?? "N/A", isDark),
            const SizedBox(height: 8),
            _buildDetailRow("Username", user?.username != null ? "@${user!.username}" : "Not set", isDark),
            const SizedBox(height: 8),
            _buildDetailRow("Phone", user?.phone ?? "Not set", isDark),
            const SizedBox(height: 8),
            _buildDetailRow("Created At", user != null ? DateFormat('yyyy-MM-dd').format(user.createdAt) : "N/A", isDark),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Close", style: TextStyle(color: AppColors.emeraldPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSm(
            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
          ).copyWith(fontSize: 10, fontWeight: FontWeight.bold),
        ),
        Text(
          value,
          style: AppTypography.labelLg(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ).copyWith(fontSize: 14),
        ),
      ],
    );
  }

  // --- Export local logs to JSON file system ---
  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    try {
      final profile = ref.read(authControllerProvider).userProfile;
      final expenses = ref.read(expenseControllerProvider).expenses;
      final fitness = ref.read(fitnessControllerProvider);

      final Map<String, dynamic> exportPayload = {
        'profile': profile?.toJson(),
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'workouts': fitness.workouts.map((w) => w.toJson()).toList(),
        'water_logs': fitness.waterLogs.map((l) => l.toJson()).toList(),
        'exported_at': DateTime.now().toIso8601String(),
        'platform': Platform.operatingSystem,
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(exportPayload);

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/fitcache_exported_logs.json');
      await file.writeAsString(jsonString);

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Theme.of(context).brightness == Brightness.dark 
                ? AppColors.darkSurface 
                : AppColors.lightSurface,
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgBorder),
            title: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: AppColors.emeraldPrimary),
                SizedBox(width: 8),
                Text("Export Successful"),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "All your physical health and fiscal ledger logs have been compiled successfully into a premium JSON file.",
                  style: AppTypography.bodyMd(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? AppColors.darkTextSecondary 
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.08),
                    borderRadius: AppRadius.baseBorder,
                  ),
                  child: Text(
                    file.path,
                    style: AppTypography.labelSm(color: Colors.blue).copyWith(fontSize: 10),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Done", style: TextStyle(color: AppColors.emeraldPrimary)),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Export failed: $e"),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = ref.watch(themeModeProvider);
    
    final authState = ref.watch(authControllerProvider);
    final userProfile = authState.userProfile;

    final String name = userProfile?.fullName ?? "FitCache User";
    final String email = SupabaseService.currentUser?.email ?? "email@example.com";
    final String username = userProfile?.username != null ? "@${userProfile!.username}" : "No username set";
    final String bio = userProfile?.bio ?? "Dedicated health & finance tracker athlete.";

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: const Text("FitCache Settings"),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.marginMobile,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            // --- Profile Meta Header Card ---
            SlideAnimation(
              direction: SlideDirection.topToBottom,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
                  borderRadius: AppRadius.lgBorder,
                  boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Large Avatar with picker capability overlay
                        GestureDetector(
                          onTap: () => _pickAndUploadImage(context, ref),
                          child: Stack(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.emeraldPrimary, width: 2),
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      userProfile?.avatarUrl ?? 
                                      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.emeraldPrimary,
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm + 4.0),
                        // Names metadata
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: AppTypography.headlineMd(
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ).copyWith(fontSize: 20, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                username,
                                style: AppTypography.labelSm(
                                  color: AppColors.emeraldPrimary,
                                ).copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                email,
                                style: AppTypography.labelSm(
                                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        bio,
                        style: AppTypography.bodyMd(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ).copyWith(fontStyle: FontStyle.italic),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ScaleTapAnimation(
                      onTap: () => _showProfileEditor(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldPrimary.withOpacity(0.08),
                          borderRadius: AppRadius.baseBorder,
                          border: Border.all(color: AppColors.emeraldPrimary.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.edit_rounded, color: AppColors.emeraldPrimary, size: 16),
                            const SizedBox(width: 8),
                            Text(
                              "Edit Account Profile Details",
                              style: AppTypography.labelSm(color: AppColors.emeraldPrimary).copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // --- Goal Settings Row Block ---
            SlideAnimation(
              direction: SlideDirection.bottomToTop,
              delay: const Duration(milliseconds: 100),
              child: _buildSettingGroup(
                title: "Personal Goals & Targets",
                isDark: isDark,
                children: [
                  _buildSettingItem(
                    icon: Icons.water_drop_rounded,
                    iconColor: Colors.blue,
                    title: "Daily Water Target",
                    value: "${userProfile?.dailyWaterTarget ?? 3000} ml",
                    onTap: () => _showProfileEditor(context),
                    isDark: isDark,
                  ),
                  _buildSettingItem(
                    icon: Icons.directions_run_rounded,
                    iconColor: Colors.orange,
                    title: "Weekly Workout Goal",
                    value: "${userProfile?.weeklyWorkoutTarget ?? 5} Days",
                    onTap: () => _showProfileEditor(context),
                    isDark: isDark,
                  ),
                  _buildSettingItem(
                    icon: Icons.account_balance_wallet_rounded,
                    iconColor: Colors.purple,
                    title: "Monthly Budget Goal",
                    value: userProfile?.monthlyBudgetGoal != null ? "\$${userProfile!.monthlyBudgetGoal}" : "Not set",
                    onTap: () => _showProfileEditor(context),
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // --- System Preference Configuration Block ---
            SlideAnimation(
              direction: SlideDirection.bottomToTop,
              delay: const Duration(milliseconds: 150),
              child: _buildSettingGroup(
                title: "App Preferences & Utilities",
                isDark: isDark,
                children: [
                  _buildSettingItem(
                    icon: Icons.nights_stay_rounded,
                    iconColor: Colors.indigo,
                    title: "Dark Mode Status",
                    isDark: isDark,
                    onTap: () {},
                    trailing: Switch(
                      value: themeMode == ThemeMode.dark,
                      activeColor: AppColors.emeraldPrimary,
                      onChanged: (val) {
                        ref.read(themeModeProvider.notifier).toggleTheme(val);
                      },
                    ),
                  ),
                  _buildSettingItem(
                    icon: Icons.notifications_active_rounded,
                    iconColor: Colors.amber,
                    title: "Push Notifications",
                    isDark: isDark,
                    onTap: () {},
                    trailing: Switch(
                      value: true,
                      activeColor: AppColors.emeraldPrimary,
                      onChanged: (val) {},
                    ),
                  ),
                  _buildSettingItem(
                    icon: Icons.info_outline_rounded,
                    iconColor: Colors.teal,
                    title: "Account Metadata",
                    value: "Inspect",
                    onTap: () => _showAccountInfo(context, ref),
                    isDark: isDark,
                  ),
                  _buildSettingItem(
                    icon: Icons.sim_card_download_rounded,
                    iconColor: AppColors.emeraldPrimary,
                    title: "Export Smart Ledger",
                    value: "JSON Logs",
                    onTap: () => _exportData(context, ref),
                    isDark: isDark,
                  ),
                  _buildSettingItem(
                    icon: Icons.logout_rounded,
                    iconColor: AppColors.error,
                    title: "Log Out Session",
                    value: "Disconnect",
                    onTap: () => ref.read(authControllerProvider.notifier).logout(),
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // --- Premium About Settings Watermark credits ---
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
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "FitCache Tracker",
                          style: AppTypography.labelLg(
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                        Text(
                          "v1.0.0 (Stable)",
                          style: AppTypography.labelSm(
                            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Developer Credit",
                          style: AppTypography.labelSm(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                        Text(
                          "Created by Suleman Ahmed",
                          style: AppTypography.labelLg(color: AppColors.emeraldPrimary).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingGroup({
    required String title,
    required List<Widget> children,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: AppTypography.labelSm(
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            border: Border.all(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
            borderRadius: AppRadius.lgBorder,
            boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? value,
    Widget? trailing,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: AppRadius.baseBorder,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: AppTypography.labelLg(
          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        ).copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: trailing ?? Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(
              value,
              style: AppTypography.labelSm(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right_rounded,
            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}

// ==========================================
// DETAILED PROFILE EDITOR SHEET PANEL
// ==========================================

class ProfileEditorSheet extends ConsumerStatefulWidget {
  const ProfileEditorSheet({super.key});

  @override
  ConsumerState<ProfileEditorSheet> createState() => _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends ConsumerState<ProfileEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _bioController;
  late final TextEditingController _budgetController;
  
  DateTime? _selectedBirthDate;
  String? _selectedGender;
  String? _selectedFitnessGoal;
  
  late double _waterSliderVal;
  late double _workoutSliderVal;

  final List<String> _genders = ["Male", "Female", "Other", "Prefer not to say"];
  final List<String> _fitnessGoals = [
    "Weight Loss",
    "Muscle Gain",
    "Stay Active",
    "Endurance Training",
    "General Fitness"
  ];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(authControllerProvider).userProfile;
    
    _nameController = TextEditingController(text: profile?.fullName);
    _usernameController = TextEditingController(text: profile?.username);
    _phoneController = TextEditingController(text: profile?.phone);
    _bioController = TextEditingController(text: profile?.bio);
    _budgetController = TextEditingController(
      text: profile?.monthlyBudgetGoal != null ? profile!.monthlyBudgetGoal.toString() : "",
    );
    
    _selectedBirthDate = profile?.birthDate;
    _selectedGender = _genders.contains(profile?.gender) ? profile?.gender : null;
    _selectedFitnessGoal = _fitnessGoals.contains(profile?.fitnessGoal) ? profile?.fitnessGoal : null;
    
    _waterSliderVal = (profile?.dailyWaterTarget ?? 3000).toDouble();
    _workoutSliderVal = (profile?.weeklyWorkoutTarget ?? 5).toDouble();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  // --- Show Date of Birth Picker Dialog ---
  Future<void> _selectBirthDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: isDark ? ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.emeraldPrimary,
              surface: AppColors.darkSurface,
            ),
          ) : ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.emeraldPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedBirthDate = picked;
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    
    final currentProfile = ref.read(authControllerProvider).userProfile;
    if (currentProfile == null) return;
    
    final updatedProfile = currentProfile.copyWith(
      fullName: _nameController.text.trim(),
      username: _usernameController.text.trim().isEmpty ? null : _usernameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
      bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
      gender: _selectedGender,
      birthDate: _selectedBirthDate,
      fitnessGoal: _selectedFitnessGoal,
      monthlyBudgetGoal: int.tryParse(_budgetController.text),
      dailyWaterTarget: _waterSliderVal.toInt(),
      weeklyWorkoutTarget: _workoutSliderVal.toInt(),
    );
    
    ref.read(authControllerProvider.notifier).updateProfile(updatedProfile);
    Navigator.of(context).pop();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile details successfully updated!"),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Edit Account Details",
                style: AppTypography.headlineMd(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                ).copyWith(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Display Name
                    CustomTextField(
                      labelText: "Display Name",
                      placeholder: "Suleman Ahmed",
                      controller: _nameController,
                      validator: (v) => v != null && v.trim().isNotEmpty ? null : "Name is required",
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Username
                    CustomTextField(
                      labelText: "Username",
                      placeholder: "suleman_ahmed",
                      controller: _usernameController,
                      prefixIcon: const Icon(Icons.alternate_email_rounded, size: 16),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Phone
                    CustomTextField(
                      labelText: "Phone Number",
                      placeholder: "+1 (555) 000-0000",
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Bio
                    CustomTextField(
                      labelText: "Bio / About",
                      placeholder: "Write a short personal bio...",
                      controller: _bioController,
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Gender Selection
                    DropdownButtonFormField<String>(
                      value: _selectedGender,
                      decoration: InputDecoration(
                        labelText: "Gender",
                        labelStyle: AppTypography.labelSm(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.baseBorder,
                          borderSide: BorderSide(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: AppRadius.baseBorder,
                          borderSide: BorderSide(color: AppColors.emeraldPrimary),
                        ),
                        filled: true,
                        fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      ),
                      dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      items: _genders.map((g) {
                        return DropdownMenuItem<String>(
                          value: g,
                          child: Text(
                            g,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedGender = val;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Birth Date Picker field
                    InkWell(
                      onTap: () => _selectBirthDate(context),
                      borderRadius: AppRadius.baseBorder,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                          borderRadius: AppRadius.baseBorder,
                          border: Border.all(
                            color: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Date of Birth",
                                  style: AppTypography.labelSm(
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  ).copyWith(fontSize: 10),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _selectedBirthDate != null 
                                      ? DateFormat('yyyy-MM-dd').format(_selectedBirthDate!) 
                                      : "Select Birthday",
                                  style: AppTypography.labelLg(
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.calendar_month_rounded,
                              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Fitness Goal Dropdown
                    DropdownButtonFormField<String>(
                      value: _selectedFitnessGoal,
                      decoration: InputDecoration(
                        labelText: "Fitness Goal",
                        labelStyle: AppTypography.labelSm(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.baseBorder,
                          borderSide: BorderSide(color: isDark ? AppColors.darkOutline : AppColors.lightOutline),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: AppRadius.baseBorder,
                          borderSide: BorderSide(color: AppColors.emeraldPrimary),
                        ),
                        filled: true,
                        fillColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      ),
                      dropdownColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      items: _fitnessGoals.map((g) {
                        return DropdownMenuItem<String>(
                          value: g,
                          child: Text(
                            g,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedFitnessGoal = val;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Monthly Budget Goal
                    CustomTextField(
                      labelText: "Monthly Expense Budget Goal",
                      placeholder: "500",
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Water Target Slider
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Daily Water Target",
                              style: AppTypography.labelLg(
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                            Text(
                              "${_waterSliderVal.toInt()} ml",
                              style: AppTypography.labelLg(color: AppColors.emeraldPrimary).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        Slider(
                          value: _waterSliderVal,
                          min: 1000,
                          max: 6000,
                          divisions: 20,
                          activeColor: AppColors.emeraldPrimary,
                          inactiveColor: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                          onChanged: (val) {
                            setState(() {
                              _waterSliderVal = val;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Workout Streak Slider
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Weekly Workout Target",
                              style: AppTypography.labelLg(
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              ),
                            ),
                            Text(
                              "${_workoutSliderVal.toInt()} Days",
                              style: AppTypography.labelLg(color: AppColors.emeraldPrimary).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        Slider(
                          value: _workoutSliderVal,
                          min: 1,
                          max: 7,
                          divisions: 6,
                          activeColor: AppColors.emeraldPrimary,
                          inactiveColor: isDark ? AppColors.darkOutline : AppColors.lightOutline,
                          onChanged: (val) {
                            setState(() {
                              _workoutSliderVal = val;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Save Settings
                    ScaleTapAnimation(
                      onTap: _submit,
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                          ),
                          borderRadius: AppRadius.pillBorder,
                          boxShadow: [isDark ? AppShadows.darkButton : AppShadows.lightButton],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Save Changes",
                          style: AppTypography.labelLg(color: Colors.white).copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
