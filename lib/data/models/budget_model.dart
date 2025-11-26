import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Budget data model
class Budget {
  final String id;
  final String name;
  final String category;
  final double amount;
  final double spent;
  final String period; // 'daily', 'weekly', 'monthly', 'yearly'
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final String? walletId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Budget({
    String? id,
    required this.name,
    required this.category,
    required this.amount,
    this.spent = 0.0,
    required this.period,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
    this.walletId,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  // Computed properties
  double get remaining => amount - spent;
  double get percentageUsed =>
      amount > 0 ? (spent / amount * 100).clamp(0, 100) : 0;
  bool get isExceeded => spent > amount;
  int get daysRemaining => endDate.difference(DateTime.now()).inDays;

  // Budget status based on percentage used
  String get status {
    if (percentageUsed >= 100) return 'exceeded';
    if (percentageUsed >= 80) return 'critical';
    if (percentageUsed >= 60) return 'warning';
    return 'good';
  }

  // From JSON
  factory Budget.fromJson(Map<String, dynamic> json) {
    // Handle date fields - can be String (ISO8601), Timestamp (Firestore), or DateTime
    DateTime parseDate(dynamic dateValue) {
      if (dateValue is Timestamp) {
        return dateValue.toDate();
      } else if (dateValue is DateTime) {
        return dateValue;
      } else if (dateValue is String) {
        return DateTime.parse(dateValue);
      } else {
        throw FormatException('Invalid date format: $dateValue');
      }
    }

    return Budget(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      spent: (json['spent'] as num?)?.toDouble() ?? 0.0,
      period: json['period'] as String,
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      isActive: json['isActive'] as bool? ?? true,
      walletId: json['walletId'] as String?,
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'amount': amount,
      'spent': spent,
      'period': period,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'walletId': walletId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Copy with
  Budget copyWith({
    String? id,
    String? name,
    String? category,
    double? amount,
    double? spent,
    String? period,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? walletId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Budget(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      spent: spent ?? this.spent,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      walletId: walletId ?? this.walletId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
