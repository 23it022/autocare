/// Expense categories for vehicle maintenance costs
enum ExpenseCategory {
  fuel,
  service,
  insurance,
  repair,
  tires,
  accessories,
  parking,
  toll,
  other,
}

/// Extension to get display names and icons for expense categories
extension ExpenseCategoryExtension on ExpenseCategory {
  String get displayName {
    switch (this) {
      case ExpenseCategory.fuel:
        return 'Fuel';
      case ExpenseCategory.service:
        return 'Service';
      case ExpenseCategory.insurance:
        return 'Insurance';
      case ExpenseCategory.repair:
        return 'Repair';
      case ExpenseCategory.tires:
        return 'Tires';
      case ExpenseCategory.accessories:
        return 'Accessories';
      case ExpenseCategory.parking:
        return 'Parking';
      case ExpenseCategory.toll:
        return 'Toll';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  String get icon {
    switch (this) {
      case ExpenseCategory.fuel:
        return '⛽';
      case ExpenseCategory.service:
        return '🔧';
      case ExpenseCategory.insurance:
        return '📋';
      case ExpenseCategory.repair:
        return '🛠️';
      case ExpenseCategory.tires:
        return '🛞';
      case ExpenseCategory.accessories:
        return '🎨';
      case ExpenseCategory.parking:
        return '🅿️';
      case ExpenseCategory.toll:
        return '🛣️';
      case ExpenseCategory.other:
        return '📦';
    }
  }
}

/// Expense model for tracking vehicle maintenance costs
class Expense {
  final String id;
  final String vehicleId;
  final ExpenseCategory category;
  final double amount;
  final DateTime date;
  final String description;

  Expense({
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.amount,
    required this.date,
    this.description = '',
  });

  Expense copyWith({
    String? id,
    String? vehicleId,
    ExpenseCategory? category,
    double? amount,
    DateTime? date,
    String? description,
  }) {
    return Expense(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'category': category.index,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      vehicleId: json['vehicleId'] as String,
      category: ExpenseCategory.values[json['category'] as int? ?? 8],
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String? ?? '',
    );
  }
}
