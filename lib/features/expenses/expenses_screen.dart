// expenses_screen.dart
// App er core Expense CRUD Manager Screen.
// Total spend indicators, horizontal category filter chips, swipe-to-delete, abong premium inputs form ekhane active.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_radius.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_shadows.dart';
import '../../core/constants/app_typography.dart';
import '../../core/animations/fade_animation.dart';
import '../../core/animations/staggered_animation.dart';
import '../../core/animations/scale_tap_animation.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/app_dropdown.dart';
import 'providers/expense_provider.dart';

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  final List<String> _categories = ['All', 'Food', 'Transport', 'Gym', 'Rent', 'Others'];

  // --- Show Bottom Sheet Form for Adding an Expense ---
  void _showAddExpenseSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final expenseState = ref.watch(expenseControllerProvider);
    final list = expenseState.filteredExpenses;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: const Text("FitCache Ledger"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(expenseControllerProvider.notifier).fetchExpenses(),
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Total Spend Card Header ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile, vertical: AppSpacing.sm),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.emeraldPrimary, AppColors.emeraldDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.lgBorder,
                boxShadow: [isDark ? AppShadows.darkCard : AppShadows.lightCard],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Total Spending Summary",
                    style: AppTypography.labelLg(color: Colors.white.withOpacity(0.8)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "৳${expenseState.totalSpent.toStringAsFixed(2)}",
                    style: AppTypography.headlineLg(color: Colors.white).copyWith(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Keep tracing smart to prevent budget overruns.",
                    style: AppTypography.labelSm(color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
          ),

          // --- Horizontal Category Filters Chips ---
          Container(
            height: 48,
            margin: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile - 4.0),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = expenseState.selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ScaleTapAnimation(
                    onTap: () {
                      ref.read(expenseControllerProvider.notifier).selectCategory(category);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.emeraldPrimary
                            : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.emeraldPrimary
                              : (isDark ? AppColors.darkOutline : AppColors.lightOutline),
                        ),
                        borderRadius: AppRadius.pillBorder,
                        boxShadow: isSelected ? [] : [isDark ? AppShadows.darkCard : AppShadows.lightCard],
                      ),
                      child: Center(
                        child: Text(
                          category,
                          style: AppTypography.labelLg(
                            color: isSelected
                                ? Colors.white
                                : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                          ).copyWith(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // --- Main Transactions List ---
          Expanded(
            child: list.isEmpty
                ? Center(
                    child: FadeAnimation(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 64,
                            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            "No transactions found inside this category.",
                            style: AppTypography.bodyMd(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.marginMobile,
                      vertical: AppSpacing.sm,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final item = list[index];
                      
                      // Swipe-to-Dismiss/Delete wrapper
                      return StaggeredAnimation(
                        index: index,
                        child: Dismissible(
                          key: Key(item.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (direction) {
                            ref.read(expenseControllerProvider.notifier).removeExpense(item.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Expense deleted: ${item.title}"),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                                shape: const RoundedRectangleBorder(borderRadius: AppRadius.baseBorder),
                              ),
                            );
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20.0),
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              borderRadius: AppRadius.lgBorder,
                            ),
                            child: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 28),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
                                    color: AppColors.emeraldPrimary.withOpacity(0.12),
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
                                        item.title,
                                        style: AppTypography.labelLg(
                                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                        ),
                                      ),
                                      Text(
                                        item.category,
                                        style: AppTypography.labelSm(
                                          color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      "৳${item.amount.toStringAsFixed(2)}",
                                      style: AppTypography.labelLg(
                                        color: AppColors.emeraldPrimary,
                                      ),
                                    ),
                                    Text(
                                      "${item.createdAt.day}/${item.createdAt.month}",
                                      style: AppTypography.labelSm(
                                        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                      ).copyWith(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseSheet(context),
        backgroundColor: AppColors.emeraldPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}

// ==========================================
// EXPENSE ADD FORM BOTTOM SHEET
// ==========================================

class AddExpenseSheet extends ConsumerStatefulWidget {
  const AddExpenseSheet({super.key});

  @override
  ConsumerState<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends ConsumerState<AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Food';

  final List<String> _catsList = ['Food', 'Transport', 'Gym', 'Rent', 'Others'];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    
    final title = _titleController.text.trim();
    final amount = double.parse(_amountController.text.trim());
    
    ref.read(expenseControllerProvider.notifier).addExpense(title, amount, _selectedCategory);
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
                  "Log New Transaction",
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

            // Title
            CustomTextField(
              labelText: "Title Reference",
              placeholder: "e.g. Subway Sandwich",
              controller: _titleController,
              validator: (v) => v != null && v.trim().isNotEmpty ? null : "Title required",
            ),
            const SizedBox(height: AppSpacing.md),

            // Amount
            CustomTextField(
              labelText: "Amount (৳ BDT)",
              placeholder: "e.g. 350.00",
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return "Amount required";
                if (double.tryParse(v) == null) return "Enter a valid number";
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Category Dropdown Selection
            AppDropdown<String>(
              labelText: "Spending Category",
              value: _selectedCategory,
              items: _catsList.map((c) {
                return DropdownMenuItem<String>(
                  value: c,
                  child: Text(c),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedCategory = val;
                  });
                }
              },
            ),
            const SizedBox(height: AppSpacing.lg),

            // Log Button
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
                  "Commit Entry",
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
