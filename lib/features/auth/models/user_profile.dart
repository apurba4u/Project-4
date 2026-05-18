// user_profile.dart
// User er profile details abong customized targets (Water target, Workouts target) model.
// Database to local json map translation er mapping ekhane define kora.

class UserProfile {
  final String id;
  final String fullName;
  final String avatarUrl;
  final int dailyWaterTargetMl;
  final int weeklyWorkoutTargetDays;
  final DateTime createdAt;

  // New Columns
  final String? username;
  final String? phone;
  final String? gender;
  final String? bio;
  final DateTime? birthDate;
  final String? fitnessGoal;
  final int? monthlyBudgetGoal;
  final int dailyWaterTarget;
  final int weeklyWorkoutTarget;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
    required this.dailyWaterTargetMl,
    required this.weeklyWorkoutTargetDays,
    required this.createdAt,
    this.username,
    this.phone,
    this.gender,
    this.bio,
    this.birthDate,
    this.fitnessGoal,
    this.monthlyBudgetGoal,
    int? dailyWaterTarget,
    int? weeklyWorkoutTarget,
  })  : dailyWaterTarget = dailyWaterTarget ?? dailyWaterTargetMl,
        weeklyWorkoutTarget = weeklyWorkoutTarget ?? weeklyWorkoutTargetDays;

  // --- Parse from JSON Map ---
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final dailyWater = json['daily_water_target'] as int? ?? json['daily_water_target_ml'] as int? ?? 3000;
    final weeklyWorkout = json['weekly_workout_target'] as int? ?? json['weekly_workout_target_days'] as int? ?? 5;
    
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'FitCache User',
      avatarUrl: json['avatar_url'] as String? ?? 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200',
      dailyWaterTargetMl: dailyWater,
      weeklyWorkoutTargetDays: weeklyWorkout,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : DateTime.now(),
      username: json['username'] as String?,
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      bio: json['bio'] as String?,
      birthDate: json['birth_date'] != null 
          ? DateTime.parse(json['birth_date'] as String) 
          : null,
      fitnessGoal: json['fitness_goal'] as String?,
      monthlyBudgetGoal: json['monthly_budget_goal'] as int?,
      dailyWaterTarget: dailyWater,
      weeklyWorkoutTarget: weeklyWorkout,
    );
  }

  // --- Convert to JSON Map ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'daily_water_target_ml': dailyWaterTargetMl,
      'weekly_workout_target_days': weeklyWorkoutTargetDays,
      'created_at': createdAt.toIso8601String(),
      'username': username,
      'phone': phone,
      'gender': gender,
      'bio': bio,
      'birth_date': birthDate?.toIso8601String().split('T').first,
      'fitness_goal': fitnessGoal,
      'monthly_budget_goal': monthlyBudgetGoal,
      'daily_water_target': dailyWaterTarget,
      'weekly_workout_target': weeklyWorkoutTarget,
    };
  }

  // --- CopyWith pattern for modifying settings ---
  UserProfile copyWith({
    String? id,
    String? fullName,
    String? avatarUrl,
    int? dailyWaterTargetMl,
    int? weeklyWorkoutTargetDays,
    DateTime? createdAt,
    String? username,
    String? phone,
    String? gender,
    String? bio,
    DateTime? birthDate,
    String? fitnessGoal,
    int? monthlyBudgetGoal,
    int? dailyWaterTarget,
    int? weeklyWorkoutTarget,
  }) {
    final dailyWater = dailyWaterTarget ?? dailyWaterTargetMl ?? this.dailyWaterTarget;
    final weeklyWorkout = weeklyWorkoutTarget ?? weeklyWorkoutTargetDays ?? this.weeklyWorkoutTarget;

    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      dailyWaterTargetMl: dailyWater,
      weeklyWorkoutTargetDays: weeklyWorkout,
      createdAt: createdAt ?? this.createdAt,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      bio: bio ?? this.bio,
      birthDate: birthDate ?? this.birthDate,
      fitnessGoal: fitnessGoal ?? this.fitnessGoal,
      monthlyBudgetGoal: monthlyBudgetGoal ?? this.monthlyBudgetGoal,
      dailyWaterTarget: dailyWater,
      weeklyWorkoutTarget: weeklyWorkout,
    );
  }
}
