import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenSettings,
    required this.onSeeAllTransactions,
    required this.onSelectTransaction,
  });

  final VoidCallback onOpenSettings;
  final VoidCallback onSeeAllTransactions;
  final ValueChanged<TransactionItem> onSelectTransaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);
    final textTheme = Theme.of(context).textTheme;
    final symbol = state.settings.currencySymbol;
    final recentTransactions = state.filteredTransactions.take(3).toList();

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good morning',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.text2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.settings.userName,
                      style: textTheme.headlineMedium,
                    ),
                  ],
                ),
                InkWell(
                  onTap: onOpenSettings,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.settings_outlined,
                      color: AppColors.ink,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            _BalanceHeroCard(
              balanceText: formatNaira(state.totalBalance, symbol: symbol),
              netText:
                  '+${formatNaira(state.totalBalance, symbol: symbol)} net this month',
              monthLabel: 'December 2026',
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: _SummaryStatCard(
                    arrowIcon: Icons.arrow_downward,
                    arrowColor: AppColors.income,
                    label: 'Income',
                    amountText: formatNaira(state.totalIncome, symbol: symbol),
                    amountColor: AppColors.income,
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: _SummaryStatCard(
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
            _MonthlyBudgetCard(
              spentText: formatNaira(state.monthlyBudgetSpent, symbol: symbol),
              limitText: formatNaira(state.monthlyBudgetLimit, symbol: symbol),
              remainingText:
                  '${formatNaira(state.monthlyBudgetRemaining, symbol: symbol)} left',
              usedPercent: (state.monthlyBudgetUsedRatio * 100).round(),
              progressValue: state.monthlyBudgetUsedRatio.clamp(0.0, 1.0),
            ),
            const SizedBox(height: AppSpace.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent transactions',
                  style: textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: onSeeAllTransactions,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'See all',
                    style: textTheme.labelLarge
                        ?.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < recentTransactions.length; i++) ...[
                    _RecentTransactionRow(
                      item: recentTransactions[i],
                      currencySymbol: symbol,
                      onTap: () => onSelectTransaction(recentTransactions[i]),
                    ),
                    if (i < recentTransactions.length - 1)
                      const Divider(
                          indent: AppSpace.lg, endIndent: AppSpace.lg),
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

class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
    required this.balanceText,
    required this.netText,
    required this.monthLabel,
  });

  final String balanceText;
  final String netText;
  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total balance',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.9),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  monthLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            balanceText,
            style: textTheme.displayLarge?.copyWith(
              color: AppColors.surface,
              fontSize: 34,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            netText,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.primarySoft,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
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

class _MonthlyBudgetCard extends StatelessWidget {
  const _MonthlyBudgetCard({
    required this.spentText,
    required this.limitText,
    required this.remainingText,
    required this.usedPercent,
    required this.progressValue,
  });

  final String spentText;
  final String limitText;
  final String remainingText;
  final int usedPercent;
  final double progressValue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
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
                'Monthly budget',
                style: textTheme.labelLarge,
              ),
              Text(
                '$usedPercent% used',
                style: textTheme.bodyMedium?.copyWith(color: AppColors.text2),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: AppColors.muted,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            '$spentText of $limitText · $remainingText',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.text2),
          ),
        ],
      ),
    );
  }
}

class _RecentTransactionRow extends StatelessWidget {
  const _RecentTransactionRow({
    required this.item,
    required this.currencySymbol,
    required this.onTap,
  });

  final TransactionItem item;
  final String currencySymbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isIncome = item.type == TransactionType.income;
    final prefix = isIncome ? '+' : '-';
    final amountColor = isIncome ? AppColors.income : AppColors.expense;
    final formattedTime = DateFormat('HH:mm').format(item.dateTime);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md + 2,
        ),
        child: Row(
          children: [
            CategoryBadge(
              icon: item.categoryIcon,
              color: item.categoryColor,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.categoryName} · $formattedTime',
                    style:
                        textTheme.bodyMedium?.copyWith(color: AppColors.text2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Text(
              '$prefix${formatNaira(item.amount, symbol: currencySymbol)}',
              style: textTheme.bodyLarge?.copyWith(
                color: amountColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
