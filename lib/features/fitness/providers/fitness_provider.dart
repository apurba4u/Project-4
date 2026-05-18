// fitness_provider.dart
// Daily physical workouts and water targets log management state notifier.
// Total water intake sum computation, calorie calculations, and sync handles ekhane controlled.

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/fitness_repository.dart';
import '../models/workout.dart';
import '../models/water_log.dart';
import '../../../services/database/supabase_service.dart';
import 'package:uuid/uuid.dart';

part 'fitness_provider.g.dart';

class FitnessState {
  final List<Workout> workouts;
  final List<WaterLog> waterLogs;
  final bool isLoading;
  final String? errorMessage;

  FitnessState({
    required this.workouts,
    required this.waterLogs,
    this.isLoading = false,
    this.errorMessage,
  });

  factory FitnessState.initial() => FitnessState(workouts: [], waterLogs: []);

  FitnessState copyWith({
    List<Workout>? workouts,
    List<WaterLog>? waterLogs,
    bool? isLoading,
    String? errorMessage,
  }) {
    return FitnessState(
      workouts: workouts ?? this.workouts,
      waterLogs: waterLogs ?? this.waterLogs,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  // --- Total water drank today (ml) ---
  int get totalWaterToday {
    return waterLogs.fold(0, (sum, log) => sum + log.amountMl);
  }

  // --- Total Calories burned today ---
  int get totalCaloriesToday {
    final now = DateTime.now();
    return workouts
        .where((w) => w.createdAt.year == now.year && w.createdAt.month == now.month && w.createdAt.day == now.day)
        .fold(0, (sum, w) => sum + w.caloriesBurned);
  }

  // --- Weekly workout active days streak count ---
  int get weeklyActiveDaysCount {
    final now = DateTime.now();
    // Get unique days where workouts happened in the last 7 days
    final weekAgo = now.subtract(const Duration(days: 7));
    final uniqueDays = workouts
        .where((w) => w.createdAt.isAfter(weekAgo))
        .map((w) => w.createdAt.day)
        .toSet();
    return uniqueDays.length;
  }
}

@riverpod
class FitnessController extends _$FitnessController {
  late final FitnessRepository _repository;

  @override
  FitnessState build() {
    _repository = FitnessRepository();
    // Pull active logging details
    fetchFitnessData();
    return FitnessState.initial();
  }

  // --- Fetch Action ---
  Future<void> fetchFitnessData() async {
    state = state.copyWith(isLoading: true);
    try {
      final workoutsList = await _repository.getWorkouts();
      final waterList = await _repository.getWaterLogs();
      state = FitnessState(
        workouts: workoutsList,
        waterLogs: waterList,
        isLoading: false,
      );

      // Trigger automatic background synchronization of offline updates
      _repository.syncOfflinePendingChanges();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll("Exception: ", ""),
      );
    }
  }

  // --- Log Workout Action ---
  Future<void> addWorkout(String name, int calories, int durationMinutes) async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    final newWorkout = Workout(
      id: const Uuid().v4(),
      userId: user.id,
      workoutName: name.trim(),
      caloriesBurned: calories,
      duration: durationMinutes,
      createdAt: DateTime.now(),
    );

    // Optimistic fast updates
    final updatedList = List<Workout>.from(state.workouts)..insert(0, newWorkout);
    state = state.copyWith(workouts: updatedList);

    try {
      await _repository.logWorkout(newWorkout);
    } catch (e) {
      // Fallback handled in repository
    }
  }

  // --- Log Water Intake Action ---
  Future<void> addWaterIntake(int amountMl) async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    final newWaterLog = WaterLog(
      id: const Uuid().v4(),
      userId: user.id,
      amountMl: amountMl,
      createdAt: DateTime.now(),
    );

    // Optimistic fast updates
    final updatedList = List<WaterLog>.from(state.waterLogs)..insert(0, newWaterLog);
    state = state.copyWith(waterLogs: updatedList);

    try {
      await _repository.logWater(newWaterLog);
    } catch (e) {
      // Fallback handled in repository
    }
  }
}
