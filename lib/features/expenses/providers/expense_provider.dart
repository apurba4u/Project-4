// expense_provider.dart
// Expenses data list manage korar Riverpod dynamic state notifier.
// Category filter chips toggle and additions, deletions updating ekhane control kora.

import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/expense_repository.dart';
import '../models/expense.dart';
import '../../../services/database/supabase_service.dart';
import 'package:uuid/uuid.dart';

part 'expense_provider.g.dart';

class ExpenseState {
  final List<Expense> expenses;
  final bool isLoading;
  final String? errorMessage;
  final String selectedCategory; // 'All' default or category filters

  ExpenseState({
    required this.expenses,
    this.isLoading = false,
    this.errorMessage,
    this.selectedCategory = 'All',
  });

  factory ExpenseState.initial() => ExpenseState(expenses: []);

  ExpenseState copyWith({
    List<Expense>? expenses,
    bool? isLoading,
    String? errorMessage,
    String? selectedCategory,
  }) {
    return ExpenseState(
      expenses: expenses ?? this.expenses,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, // Reset if null
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }

  // --- Filtered expenses based on category ---
  List<Expense> get filteredExpenses {
    if (selectedCategory == 'All') return expenses;
    return expenses.where((e) => e.category.toLowerCase() == selectedCategory.toLowerCase()).toList();
  }

  // --- Total Spent sum calculate ---
  double get totalSpent {
    return expenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  // --- Monthly Spent calculation ---
  double get monthlySpent {
    final now = DateTime.now();
    return expenses
        .where((e) => e.createdAt.year == now.year && e.createdAt.month == now.month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }
}

@riverpod
class ExpenseController extends _$ExpenseController {
  late final ExpenseRepository _repository;

  @override
  ExpenseState build() {
    _repository = ExpenseRepository();
    // Fetch initial list
    fetchExpenses();
    return ExpenseState.initial();
  }

  // --- Fetch Action ---
  Future<void> fetchExpenses() async {
    state = state.copyWith(isLoading: true);
    try {
      final list = await _repository.getExpenses();
      state = state.copyWith(expenses: list, isLoading: false);
      
      // Attempt background batch sync of pending changes if any
      _repository.syncOfflinePendingChanges();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll("Exception: ", ""),
      );
    }
  }

  // --- Add/Create Action ---
  Future<void> addExpense(String title, double amount, String category) async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    final newExpense = Expense(
      id: const Uuid().v4(),
      userId: user.id,
      title: title.trim(),
      category: category,
      amount: amount,
      createdAt: DateTime.now(),
    );

    // Dynamic Optimistic state updates for instant rendering
    final updatedList = List<Expense>.from(state.expenses)..insert(0, newExpense);
    state = state.copyWith(expenses: updatedList);

    try {
      await _repository.createExpense(newExpense);
    } catch (e) {
      // Offline fallback already registered inside repo
    }
  }

  // --- Delete Action ---
  Future<void> removeExpense(String id) async {
    final updatedList = List<Expense>.from(state.expenses)..removeWhere((e) => e.id == id);
    state = state.copyWith(expenses: updatedList);

    try {
      await _repository.deleteExpense(id);
    } catch (e) {
      // Offline fallback registered in repo
    }
  }

  // --- Filter Category Switch Action ---
  void selectCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }
}
