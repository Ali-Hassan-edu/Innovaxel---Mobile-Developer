import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  String category;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String notes;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes = '',
  });

  Expense copyWith({
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    String? notes,
  }) {
    return Expense(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
    );
  }
}

/// Predefined expense categories with associated emoji icons
class ExpenseCategory {
  static const List<Map<String, String>> all = [
    {'name': 'Food', 'icon': '🍔'},
    {'name': 'Transport', 'icon': '🚗'},
    {'name': 'Utilities', 'icon': '💡'},
    {'name': 'Shopping', 'icon': '🛍️'},
    {'name': 'Health', 'icon': '💊'},
    {'name': 'Entertainment', 'icon': '🎬'},
    {'name': 'Education', 'icon': '📚'},
    {'name': 'Other', 'icon': '📌'},
  ];

  static String iconFor(String category) {
    final match = all.firstWhere(
      (c) => c['name'] == category,
      orElse: () => {'name': 'Other', 'icon': '📌'},
    );
    return match['icon']!;
  }

  static List<String> get names => all.map((c) => c['name']!).toList();
}
