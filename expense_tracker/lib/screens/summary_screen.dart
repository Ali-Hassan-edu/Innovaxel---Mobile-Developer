import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(totalSpentProvider);
    final categoryTotals = ref.watch(categoryTotalsProvider);
    final allExpenses = ref.watch(expenseProvider);

    if (allExpenses.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('📊', style: TextStyle(fontSize: 52)),
              SizedBox(height: 16),
              Text('No data yet',
                  style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Text('Add some expenses to see your summary',
                  style:
                      TextStyle(color: AppTheme.textMuted, fontSize: 14)),
            ],
          ),
        ),
      );
    }

    final sorted = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Summary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Total card ─────────────────────────────────────────────────
          _TotalCard(total: total, count: allExpenses.length)
              .animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.1),

          const SizedBox(height: 16),

          // ── Pie chart ─────────────────────────────────────────────────
          _PieChartCard(categoryTotals: categoryTotals, total: total)
              .animate()
              .fadeIn(duration: 300.ms, delay: 100.ms),

          const SizedBox(height: 16),

          // ── Category breakdown ────────────────────────────────────────
          _SectionTitle('Category Breakdown'),
          const SizedBox(height: 10),
          ...sorted.asMap().entries.map((entry) {
            final i = entry.key;
            final cat = entry.value;
            return _CategoryRow(
              category: cat.key,
              amount: cat.value,
              total: total,
              index: i,
            );
          }),

          const SizedBox(height: 16),

          // ── Recent activity ───────────────────────────────────────────
          _SectionTitle('Recent Activity'),
          const SizedBox(height: 10),
          _RecentActivity(expenses: allExpenses.take(5).toList()),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ── Total Card ─────────────────────────────────────────────────────────────────

class _TotalCard extends StatelessWidget {
  final double total;
  final int count;
  const _TotalCard({required this.total, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accent.withOpacity(0.15),
            AppTheme.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'TOTAL SPENT',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                Formatters.currency(total),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$count expenses recorded',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.accentGlow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppTheme.accent,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Pie Chart Card ─────────────────────────────────────────────────────────────

class _PieChartCard extends StatefulWidget {
  final Map<String, double> categoryTotals;
  final double total;
  const _PieChartCard(
      {required this.categoryTotals, required this.total});

  @override
  State<_PieChartCard> createState() => _PieChartCardState();
}

class _PieChartCardState extends State<_PieChartCard> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final entries = widget.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final sections = entries.asMap().entries.map((entry) {
      final i = entry.key;
      final cat = entry.value;
      final color = AppTheme.categoryColor(cat.key);
      final isTouched = i == _touchedIndex;
      final pct = (cat.value / widget.total * 100);

      return PieChartSectionData(
        color: color,
        value: cat.value,
        title: isTouched ? '${pct.toStringAsFixed(1)}%' : '',
        radius: isTouched ? 72 : 62,
        titleStyle: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        badgeWidget: isTouched
            ? null
            : null,
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SPENDING BREAKDOWN',
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                response == null ||
                                response.touchedSection == null) {
                              _touchedIndex = -1;
                              return;
                            }
                            _touchedIndex =
                                response.touchedSection!.touchedSectionIndex;
                          });
                        },
                      ),
                      sections: sections,
                      centerSpaceRadius: 50,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Legend
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: entries.map((e) {
                    final color = AppTheme.categoryColor(e.key);
                    final pct = (e.value / widget.total * 100);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${e.key} ${pct.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Category Row ───────────────────────────────────────────────────────────────

class _CategoryRow extends StatelessWidget {
  final String category;
  final double amount;
  final double total;
  final int index;

  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.total,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.categoryColor(category);
    final icon = ExpenseCategory.iconFor(category);
    final pct = total > 0 ? amount / total : 0.0;

    return Animate(
      effects: [
        FadeEffect(
            delay: Duration(milliseconds: index * 60), duration: 250.ms),
        SlideEffect(
          begin: const Offset(0.05, 0),
          end: Offset.zero,
          delay: Duration(milliseconds: index * 60),
          duration: 250.ms,
        ),
      ],
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Text(
                  category,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  Formatters.currency(amount),
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(pct * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 4,
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Recent Activity ────────────────────────────────────────────────────────────

class _RecentActivity extends StatelessWidget {
  final List<Expense> expenses;
  const _RecentActivity({required this.expenses});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: expenses.asMap().entries.map((entry) {
          final i = entry.key;
          final e = entry.value;
          final color = AppTheme.categoryColor(e.category);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Text(
                      ExpenseCategory.iconFor(e.category),
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.title,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            Formatters.relativeDate(e.date),
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      Formatters.currency(e.amount),
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (i < expenses.length - 1)
                const Divider(height: 1, indent: 40),
            ],
          );
        }).toList(),
      ),
    ).animate().fadeIn(duration: 300.ms, delay: 200.ms);
  }
}

// ── Section Title ──────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Text(
        title,
        style: const TextStyle(
          color: AppTheme.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      );
}
