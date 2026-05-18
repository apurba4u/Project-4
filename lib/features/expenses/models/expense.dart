// expense.dart
// Transaction log entries manage korar data structure schema model.
// Double validation abong amount conversions calculations handle kora hoyeche.

class Expense {
  final String id;
  final String userId;
  final String title;
  final String category;
  final double amount;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.userId,
    required this.title,
    required this.category,
    required this.amount,
    required this.createdAt,
  });

  // --- Parse from JSON ---
  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String? ?? 'Untitled Expense',
      category: json['category'] as String? ?? 'Others',
      amount: json['amount'] != null ? double.parse(json['amount'].toString()) : 0.0,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : DateTime.now(),
    );
  }

  // --- Convert to JSON ---
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'category': category,
      'amount': amount,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // --- CopyWith pattern for quick inline local editing ---
  Expense copyWith({
    String? id,
    String? userId,
    String? title,
    String? category,
    double? amount,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
