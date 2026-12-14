import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class _CategoryBreakdownEntry {
  const _CategoryBreakdownEntry({
    required this.name,
    required this.amount,
    required this.percent,
    required this.color,
    required this.icon,
  });

  final String name;
  final double amount;
  final int percent;
  final Color color;
  final IconData icon;
}

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  List<_CategoryBreakdownEntry> _computeBreakdown(
      List<TransactionItem> transactions) {
    final expenses =
        transactions.where((t) => t.type == TransactionType.expense).toList();
    final totalExp = expenses.fold(0.0, (sum, t) => sum + t.amount);
    if (totalExp <= 0) return const [];

    final grouped = <String, double>{};
    final colors = <String, Color>{};
    final icons = <String, IconData>{};

    for (final tx in expenses) {
      grouped[tx.categoryName] = (grouped[tx.categoryName] ?? 0) + tx.amount;
      colors[tx.categoryName] = tx.categoryColor;
      icons[tx.categoryName] = tx.categoryIcon;
    }

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedEntries.map((entry) {
      final pct = ((entry.value / totalExp) * 100).round();
      return _CategoryBreakdownEntry(
        name: entry.key,
        amount: entry.value,
        percent: pct,
        color: colors[entry.key] ?? AppColors.primary,
        icon: icons[entry.key] ?? Icons.more_horiz,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);
    final notifier = ref.read(financeProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final symbol = state.settings.currencySymbol;
    final breakdown = _computeBreakdown(state.transactions);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.lg,
          AppSpace.lg,
          AppSpace.xxl * 2.5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Insights', style: textTheme.headlineMedium),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md + 2,
                    vertical: AppSpace.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.insightsMonthLabel,
                      isDense: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        size: 18,
                        color: AppColors.ink,
                      ),
                      style: textTheme.labelLarge,
                      items: const [
                        DropdownMenuItem(
                            value: 'December', child: Text('December')),
                        DropdownMenuItem(
                            value: 'November', child: Text('November')),
                        DropdownMenuItem(
                            value: 'October', child: Text('October')),
                      ],
                      onChanged: (value) {
                        if (value != null)
                          notifier.setInsightsMonthLabel(value);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                Expanded(
                  child: _InsightStatCard(
                    arrowIcon: Icons.arrow_downward,
                    arrowColor: AppColors.income,
                    label: 'Income',
                    amountText: formatNaira(state.totalIncome, symbol: symbol),
                    amountColor: AppColors.income,
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: _InsightStatCard(
                    arrowIcon: Icons.arrow_upward,
                    arrowColor: AppColors.expense,
                    label: 'Expenses',
                    amountText:
                        formatNaira(state.totalExpenses, symbol: symbol),
                    amountColor: AppColors.expense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly income vs expenses',
                        style: textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Row(
                    children: const [
                      _LegendDot(color: AppColors.income, label: 'Income'),
                      SizedBox(width: AppSpace.lg),
                      _LegendDot(color: AppColors.expense, label: 'Expenses'),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        maxY: 360,
                        barTouchData: BarTouchData(enabled: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 100,
                          getDrawingHorizontalLine: (value) {
                            return const FlLine(
                              color: AppColors.border,
                              strokeWidth: 1,
                              dashArray: [4, 4],
                            );
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              interval: 100,
                              getTitlesWidget: (value, meta) {
                                if (value == 0 ||
                                    value == 100 ||
                                    value == 200 ||
                                    value == 300) {
                                  return Text(
                                    '${value.toInt()}k',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.text3,
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 ||
                                    idx >= state.monthlySummaries.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding:
                                      const EdgeInsets.only(top: AppSpace.sm),
                                  child: Text(
                                    state.monthlySummaries[idx].monthLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.text3,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: [
                          for (var i = 0;
                              i < state.monthlySummaries.length;
                              i++)
                            BarChartGroupData(
                              x: i,
                              barsSpace: 4,
                              barRods: [
                                BarChartRodData(
                                  toY:
                                      state.monthlySummaries[i].incomeThousands,
                                  color: AppColors.income,
                                  width: 8,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3),
                                  ),
                                ),
                                BarChartRodData(
                                  toY: state
                                      .monthlySummaries[i].expensesThousands,
                                  color: AppColors.expense,
                                  width: 8,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(3),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spending by category',
                    style: textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpace.lg),
                  if (breakdown.isEmpty)
                    Text(
                      'No expense data for this period.',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.text2),
                    )
                  else
                    for (var i = 0; i < breakdown.length; i++) ...[
                      _CategoryBreakdownRow(
                        entry: breakdown[i],
                        currencySymbol: symbol,
                      ),
                      if (i < breakdown.length - 1)
                        const SizedBox(height: AppSpace.lg),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightStatCard extends StatelessWidget {
  const _InsightStatCard({
    required this.arrowIcon,
    required this.arrowColor,
    required this.label,
    required this.amountText,
    required this.amountColor,
  });

  final IconData arrowIcon;
  final Color arrowColor;
  final String label;
  final String amountText;
  final Color amountColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(arrowIcon, size: 16, color: arrowColor),
              const SizedBox(width: AppSpace.xs + 2),
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.text2),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            amountText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleLarge?.copyWith(
              color: amountColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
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
        const SizedBox(width: AppSpace.xs + 2),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(color: AppColors.text2),
        ),
      ],
    );
  }
}

class _CategoryBreakdownRow extends StatelessWidget {
  const _CategoryBreakdownRow({
    required this.entry,
    required this.currencySymbol,
  });

  final _CategoryBreakdownEntry entry;
  final String currencySymbol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Row(
          children: [
            CategoryBadge(
              icon: entry.icon,
              color: entry.color,
              size: 36,
              iconSize: 18,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Text(
                entry.name,
                style:
                    textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            Text(
              '${formatNaira(entry.amount, symbol: currencySymbol)} · ${entry.percent}%',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: (entry.percent / 100).clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: AppColors.muted,
            valueColor: AlwaysStoppedAnimation<Color>(entry.color),
          ),
        ),
      ],
    );
  }
}
