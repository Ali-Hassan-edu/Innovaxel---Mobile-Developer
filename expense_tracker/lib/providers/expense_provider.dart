import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';

const _boxName = 'expenses';
const _uuid = Uuid();

// ── Filter State ─────────────────────────────────────────────────────────────

class ExpenseFilter {
  final String? category; // null = all categories
  final DateTime? from;
  final DateTime? to;

  const ExpenseFilter({this.category, this.from, this.to});

  ExpenseFilter copyWith({
    Object? category = _sentinel,
    DateTime? from,
    DateTime? to,
  }) {
    return ExpenseFilter(
      category: category == _sentinel ? this.category : category as String?,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }

  bool get hasActive => category != null || from != null || to != null;
}

const _sentinel = Object();

// ── Expense Notifier ──────────────────────────────────────────────────────────

class ExpenseNotifier extends StateNotifier<List<Expense>> {
  ExpenseNotifier() : super([]) {
    _load();
  }

  Box<Expense>? _box;

  Future<void> _load() async {
    _box = await Hive.openBox<Expense>(_boxName);
    state = _sorted(_box!.values.toList());
  }

  List<Expense> _sorted(List<Expense> list) {
    final sorted = [...list];
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  Future<void> addExpense({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
    String notes = '',
  }) async {
    final expense = Expense(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      category: category,
      date: date,
      notes: notes,
    );
    await _box!.put(expense.id, expense);
    state = _sorted(_box!.values.toList());
  }

  Future<void> updateExpense(Expense updated) async {
    await _box!.put(updated.id, updated);
    state = _sorted(_box!.values.toList());
  }

  Future<void> deleteExpense(String id) async {
    await _box!.delete(id);
    state = _sorted(_box!.values.toList());
  }

  // Summary helpers
  double get totalSpent => state.fold(0, (sum, e) => sum + e.amount);

  Map<String, double> get categoryTotals {
    final map = <String, double>{};
    for (final e in state) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }
    return map;
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

final expenseProvider = StateNotifierProvider<ExpenseNotifier, List<Expense>>(
  (ref) => ExpenseNotifier(),
);

final filterProvider = StateProvider<ExpenseFilter>(
  (ref) => const ExpenseFilter(),
);

/// Derived: expenses after applying active filters
final filteredExpensesProvider = Provider<List<Expense>>((ref) {
  final all = ref.watch(expenseProvider);
  final filter = ref.watch(filterProvider);

  return all.where((e) {
    if (filter.category != null && e.category != filter.category) return false;
    if (filter.from != null && e.date.isBefore(filter.from!)) return false;
    if (filter.to != null &&
        e.date.isAfter(filter.to!.add(const Duration(days: 1)))) {
      return false;
    }
    return true;
  }).toList();
});

/// Total spent (across ALL expenses, unfiltered — for the summary)
final totalSpentProvider = Provider<double>((ref) {
  final all = ref.watch(expenseProvider);
  return all.fold(0, (sum, e) => sum + e.amount);
});

/// Category breakdown map
final categoryTotalsProvider = Provider<Map<String, double>>((ref) {
  final all = ref.watch(expenseProvider);
  final map = <String, double>{};
  for (final e in all) {
    map[e.category] = (map[e.category] ?? 0) + e.amount;
  }
  return map;
});
