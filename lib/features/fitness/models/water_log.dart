// water_log.dart
// Daily water consumption logs model definition.
// Intake measurements (mililiters) details centralize dynamic serialization perform kore.

class WaterLog {
  final String id;
  final String userId;
  final int amountMl;
  final DateTime createdAt;

  WaterLog({
    required this.id,
    required this.userId,
    required this.amountMl,
    required this.createdAt,
  });

  // --- Parse from JSON ---
  factory WaterLog.fromJson(Map<String, dynamic> json) {
    return WaterLog(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amountMl: json['amount_ml'] as int? ?? 250,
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
      'amount_ml': amountMl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  WaterLog copyWith({
    String? id,
    String? userId,
    int? amountMl,
    DateTime? createdAt,
  }) {
    return WaterLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amountMl: amountMl ?? this.amountMl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
