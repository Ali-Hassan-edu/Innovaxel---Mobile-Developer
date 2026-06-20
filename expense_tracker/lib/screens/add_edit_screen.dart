import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  final Expense? expense; // null = add mode

  const AddEditScreen({super.key, this.expense});

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _notesCtrl;
  late String _selectedCategory;
  late DateTime _selectedDate;
  bool _saving = false;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _amountCtrl =
        TextEditingController(text: e != null ? e.amount.toString() : '');
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _selectedCategory = e?.category ?? ExpenseCategory.names.first;
    _selectedDate = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppTheme.accent,
            surface: AppTheme.surfaceElevated,
            onSurface: AppTheme.textPrimary,
          ),
          dialogTheme: const DialogThemeData(backgroundColor: AppTheme.surface),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final notifier = ref.read(expenseProvider.notifier);
    final amount = double.parse(_amountCtrl.text.trim());

    if (_isEditing) {
      final updated = widget.expense!.copyWith(
        title: _titleCtrl.text.trim(),
        amount: amount,
        category: _selectedCategory,
        date: _selectedDate,
        notes: _notesCtrl.text.trim(),
      );
      await notifier.updateExpense(updated);
    } else {
      await notifier.addExpense(
        title: _titleCtrl.text.trim(),
        amount: amount,
        category: _selectedCategory,
        date: _selectedDate,
        notes: _notesCtrl.text.trim(),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Expense' : 'Add Expense'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Title ───────────────────────────────────────────────────
              const _FieldLabel('Title'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleCtrl,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. Dinner with friends',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Title is required';
                  }
                  if (v.trim().length < 2) {
                    return 'Title must be at least 2 characters';
                  }
                  return null;
                },
              ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1),

              const SizedBox(height: 20),

              // ── Amount ──────────────────────────────────────────────────
              const _FieldLabel('Amount (Rs)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountCtrl,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. 2200',
                  prefixText: 'Rs ',
                  prefixStyle: TextStyle(color: AppTheme.accent),
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Amount is required';
                  }
                  final val = double.tryParse(v.trim());
                  if (val == null) return 'Enter a valid number';
                  if (val <= 0) return 'Amount must be greater than 0';
                  if (val > 10000000) return 'Amount seems too large';
                  return null;
                },
              )
                  .animate()
                  .fadeIn(duration: 200.ms, delay: 50.ms)
                  .slideY(begin: 0.1),

              const SizedBox(height: 20),

              // ── Category ─────────────────────────────────────────────────
              const _FieldLabel('Category'),
              const SizedBox(height: 10),
              _CategorySelector(
                selected: _selectedCategory,
                onChanged: (v) => setState(() => _selectedCategory = v),
              ).animate().fadeIn(duration: 200.ms, delay: 100.ms),

              const SizedBox(height: 20),

              // ── Date ─────────────────────────────────────────────────────
              const _FieldLabel('Date'),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 18, color: AppTheme.textSecondary),
                      const SizedBox(width: 12),
                      Text(
                        Formatters.dateFull(_selectedDate),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right,
                          color: AppTheme.textMuted, size: 18),
                    ],
                  ),
                ),
              ).animate().fadeIn(duration: 200.ms, delay: 150.ms),

              const SizedBox(height: 20),

              // ── Notes ─────────────────────────────────────────────────────
              const _FieldLabel('Notes  (optional)'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesCtrl,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Any additional details...',
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ).animate().fadeIn(duration: 200.ms, delay: 200.ms),

              const SizedBox(height: 32),

              // ── Save Button ───────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isEditing ? 'Save Changes' : 'Add Expense',
                          style: const TextStyle(fontSize: 15),
                        ),
                ),
              ).animate().fadeIn(duration: 200.ms, delay: 250.ms),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Helper Widgets ─────────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _CategorySelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: ExpenseCategory.all.map((cat) {
        final name = cat['name']!;
        final icon = cat['icon']!;
        final isSelected = selected == name;
        final color = AppTheme.categoryColor(name);

        return GestureDetector(
          onTap: () => onChanged(name),
          child: AnimatedContainer(
            duration: 180.ms,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? color.withOpacity(0.15)
                  : AppTheme.surfaceElevated,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? color : AppTheme.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(icon, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: 6),
                Text(
                  name,
                  style: TextStyle(
                    color: isSelected ? color : AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
