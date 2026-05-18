// hive_service.dart
// Offline-first approach maintain korar jonno local database Hive setup er core controller.
// Remote network drop holeo cached local data instantly render korbe abong sync updates handle korbe.

import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  HiveService._();

  static const String _profileBoxName = 'profile_box';
  static const String _expensesBoxName = 'expenses_box';
  static const String _workoutsBoxName = 'workouts_box';
  static const String _waterLogsBoxName = 'water_logs_box';
  static const String _pendingSyncBoxName = 'pending_sync_box'; // Syncs offline records once online

  // --- Initialize Hive ---
  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Open necessary boxes
    await Hive.openBox(_profileBoxName);
    await Hive.openBox(_expensesBoxName);
    await Hive.openBox(_workoutsBoxName);
    await Hive.openBox(_waterLogsBoxName);
    await Hive.openBox(_pendingSyncBoxName);
  }

  // --- Clear All Local Cached Data (On Logout) ---
  static Future<void> clearAll() async {
    await Hive.box(_profileBoxName).clear();
    await Hive.box(_expensesBoxName).clear();
    await Hive.box(_workoutsBoxName).clear();
    await Hive.box(_waterLogsBoxName).clear();
    await Hive.box(_pendingSyncBoxName).clear();
  }

  // ==========================================
  // 1. PROFILE CACHE MANAGEMENT
  // ==========================================
  
  static Future<void> saveProfile(Map<String, dynamic> profileJson) async {
    final box = Hive.box(_profileBoxName);
    await box.put('current_user_profile', jsonEncode(profileJson));
  }

  static Map<String, dynamic>? getProfile() {
    final box = Hive.box(_profileBoxName);
    final data = box.get('current_user_profile');
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  // ==========================================
  // 2. EXPENSES CACHE MANAGEMENT
  // ==========================================

  static Future<void> saveExpenses(List<Map<String, dynamic>> expensesJsonList) async {
    final box = Hive.box(_expensesBoxName);
    final String data = jsonEncode(expensesJsonList);
    await box.put('cached_expenses', data);
  }

  static List<Map<String, dynamic>> getExpenses() {
    final box = Hive.box(_expensesBoxName);
    final data = box.get('cached_expenses');
    if (data == null) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // ==========================================
  // 3. WORKOUTS CACHE MANAGEMENT
  // ==========================================

  static Future<void> saveWorkouts(List<Map<String, dynamic>> workoutsJsonList) async {
    final box = Hive.box(_workoutsBoxName);
    final String data = jsonEncode(workoutsJsonList);
    await box.put('cached_workouts', data);
  }

  static List<Map<String, dynamic>> getWorkouts() {
    final box = Hive.box(_workoutsBoxName);
    final data = box.get('cached_workouts');
    if (data == null) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // ==========================================
  // 4. WATER LOGS CACHE MANAGEMENT
  // ==========================================

  static Future<void> saveWaterLogs(List<Map<String, dynamic>> waterLogsJsonList) async {
    final box = Hive.box(_waterLogsBoxName);
    final String data = jsonEncode(waterLogsJsonList);
    await box.put('cached_water_logs', data);
  }

  static List<Map<String, dynamic>> getWaterLogs() {
    final box = Hive.box(_waterLogsBoxName);
    final data = box.get('cached_water_logs');
    if (data == null) return [];
    final List<dynamic> decoded = jsonDecode(data);
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // ==========================================
  // 5. OFFLINE SYNC QUEUE MANAGEMENT
  // ==========================================

  static Future<void> queuePendingSync(String actionType, Map<String, dynamic> payload) async {
    final box = Hive.box(_pendingSyncBoxName);
    final syncItem = {
      'action': actionType, // 'add_expense', 'add_workout', 'add_water', etc.
      'payload': payload,
      'timestamp': DateTime.now().toIso8601String(),
    };
    final String currentQueueStr = box.get('sync_queue') ?? '[]';
    final List<dynamic> currentQueue = jsonDecode(currentQueueStr);
    currentQueue.add(syncItem);
    await box.put('sync_queue', jsonEncode(currentQueue));
  }

  static List<Map<String, dynamic>> getPendingSyncQueue() {
    final box = Hive.box(_pendingSyncBoxName);
    final String? queueStr = box.get('sync_queue');
    if (queueStr == null) return [];
    final List<dynamic> decoded = jsonDecode(queueStr);
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> clearPendingSyncQueue() async {
    final box = Hive.box(_pendingSyncBoxName);
    await box.delete('sync_queue');
  }
}
