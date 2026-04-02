import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/expense.dart';
import '../../providers/expense_provider.dart';
import '../../utils/date_utils.dart';
import '../../utils/theme.dart';
import '../../widgets/empty_state.dart';

/// Analytics screen with bar and pie charts for expense tracking.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _selectedYear = DateTime.now().year;

  // Colors for pie chart segments
  static const List<Color> _chartColors = [
    AppTheme.primaryPurple,
    AppTheme.accentTeal,
    AppTheme.accentPink,
    AppTheme.accentOrange,
    AppTheme.accentYellow,
    AppTheme.infoBlue,
    AppTheme.successGreen,
    AppTheme.errorRed,
    Color(0xFF8338EC),
  ];

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(expenseProvider);
    final expenseNotifier = ref.read(expenseProvider.notifier);
    final monthlyData = expenseNotifier.getMonthlyExpenses(_selectedYear);
    final categoryData = expenseNotifier.getExpensesByCategory();
    final totalExpenses = expenseNotifier.getTotalExpenses();
    final monthlyTotal = expenseNotifier.getCurrentMonthExpenses();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          // Year selector
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: DropdownButton<int>(
              value: _selectedYear,
              underline: const SizedBox.shrink(),
              items: List.generate(5, (i) => DateTime.now().year - i)
                  .map((year) => DropdownMenuItem(
                        value: year,
                        child: Text(
                          year.toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ))
                  .toList(),
              onChanged: (year) {
                if (year != null) {
                  setState(() => _selectedYear = year);
                }
              },
            ),
          ),
        ],
      ),
      body: expenses.isEmpty
          ? const EmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'No expense data',
              subtitle: 'Add expenses to see analytics',
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary row
                  Row(
                    children: [
                      Expanded(
                        child: _summaryBox(
                          context,
                          'This Month',
                          AppDateUtils.formatCurrency(monthlyTotal),
                          AppTheme.accentTeal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _summaryBox(
                          context,
                          'Total',
                          AppDateUtils.formatCurrency(totalExpenses),
                          AppTheme.accentPink,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ==================== Monthly Bar Chart ====================
                  Text(
                    'Monthly Expenses ($_selectedYear)',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 220,
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.1),
                      ),
                    ),
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: _getMaxY(monthlyData),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => isDark
                                ? AppTheme.darkElevated
                                : Colors.white,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              return BarTooltipItem(
                                '${AppDateUtils.getMonthAbbr(group.x + 1)}\n${AppDateUtils.formatCurrency(rod.toY)}',
                                TextStyle(
                                  color: AppTheme.primaryPurple,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    AppDateUtils.getMonthAbbr(value.toInt() + 1),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.5),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 45,
                              getTitlesWidget: (value, meta) {
                                if (value == 0) return const SizedBox.shrink();
                                return Text(
                                  _formatCompact(value),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.4),
                                  ),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: _getMaxY(monthlyData) / 4,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.05),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(12, (index) {
                          final value = monthlyData[index + 1] ?? 0;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: value,
                                width: 16,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    AppTheme.primaryPurple.withValues(alpha: 0.6),
                                    AppTheme.primaryPurple,
                                  ],
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==================== Category Pie Chart ====================
                  if (categoryData.isNotEmpty) ...[
                    const Text(
                      'Expense by Category',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.1),
                        ),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 200,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 50,
                                sections: _buildPieSections(categoryData, totalExpenses),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Legend
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: categoryData.entries.map((entry) {
                              final colorIndex = entry.key.index % _chartColors.length;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: _chartColors[colorIndex],
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${entry.key.displayName} (${AppDateUtils.formatCurrency(entry.value)})',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  List<PieChartSectionData> _buildPieSections(
      Map<ExpenseCategory, double> data, double total) {
    return data.entries.map((entry) {
      final colorIndex = entry.key.index % _chartColors.length;
      final percentage = total > 0 ? (entry.value / total * 100) : 0;
      return PieChartSectionData(
        color: _chartColors[colorIndex],
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Widget _summaryBox(
      BuildContext context, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  double _getMaxY(Map<int, double> data) {
    final max = data.values.fold(0.0, (a, b) => a > b ? a : b);
    return max == 0 ? 1000 : max * 1.2;
  }

  String _formatCompact(double value) {
    if (value >= 100000) return '${(value / 100000).toStringAsFixed(1)}L';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}K';
    return value.toStringAsFixed(0);
  }
}
