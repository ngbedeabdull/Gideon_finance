import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  double _spentForCategory(
      List<TransactionItem> transactions, String categoryName) {
    return transactions
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              t.categoryName.toLowerCase() == categoryName.toLowerCase(),
        )
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Future<void> _showEditBudgetDialog(
    BuildContext context,
    WidgetRef ref,
    CategoryBudget budget,
    String currencySymbol,
  ) async {
    final textTheme = Theme.of(context).textTheme;
    final controller = TextEditingController(
      text: budget.limitAmount.toStringAsFixed(0),
    );
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              title: Text(
                'Edit ${budget.categoryName} budget',
                style: textTheme.titleLarge,
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set monthly spending limit',
                    style:
                        textTheme.bodyMedium?.copyWith(color: AppColors.text2),
                  ),
                  const SizedBox(height: AppSpace.md),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    onChanged: (_) {
                      if (errorText != null) {
                        setLocalState(() => errorText = null);
                      }
                    },
                    decoration: InputDecoration(
                      prefixText: '$currencySymbol ',
                      hintText: '0',
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Cancel',
                    style:
                        textTheme.labelLarge?.copyWith(color: AppColors.text2),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final clean = controller.text.replaceAll(',', '').trim();
                    final parsed = double.tryParse(clean);
                    if (parsed == null || parsed <= 0) {
                      setLocalState(() {
                        errorText = 'Enter a limit greater than 0';
                      });
                      return;
                    }
                    ref
                        .read(financeProvider.notifier)
                        .updateBudgetLimit(budget.categoryName, parsed);
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(
                    'Save',
                    style: textTheme.labelLarge
                        ?.copyWith(color: AppColors.surface),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);
    final textTheme = Theme.of(context).textTheme;
    final symbol = state.settings.currencySymbol;

    final totalSpent = state.monthlyBudgetSpent;
    final totalLimit = state.monthlyBudgetLimit;
    final totalRemaining = state.monthlyBudgetRemaining;
    final totalUsedPct = (state.monthlyBudgetUsedRatio * 100).round();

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
                Text('Budgets', style: textTheme.headlineMedium),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 15,
                        color: AppColors.ink,
                      ),
                      const SizedBox(width: AppSpace.xs + 2),
                      Text(
                        'Dec 2026',
                        style: textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
              ],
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Monthly budget', style: textTheme.titleLarge),
                      Text(
                        '$totalUsedPct% used',
                        style: textTheme.bodyMedium
                            ?.copyWith(color: AppColors.text2),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    child: LinearProgressIndicator(
                      value: state.monthlyBudgetUsedRatio.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppColors.muted,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Text(
                    '${formatNaira(totalSpent, symbol: symbol)} of ${formatNaira(totalLimit, symbol: symbol)} · ${formatNaira(totalRemaining, symbol: symbol)} left',
                    style:
                        textTheme.bodyMedium?.copyWith(color: AppColors.text2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Text('Category budgets', style: textTheme.titleLarge),
            const SizedBox(height: AppSpace.md),
            for (final budget in state.budgets) ...[
              _CategoryBudgetCard(
                budget: budget,
                spentAmount:
                    _spentForCategory(state.transactions, budget.categoryName),
                currencySymbol: symbol,
                onEdit: () =>
                    _showEditBudgetDialog(context, ref, budget, symbol),
              ),
              const SizedBox(height: AppSpace.md),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryBudgetCard extends StatelessWidget {
  const _CategoryBudgetCard({
    required this.budget,
    required this.spentAmount,
    required this.currencySymbol,
    required this.onEdit,
  });

  final CategoryBudget budget;
  final double spentAmount;
  final String currencySymbol;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ratio =
        budget.limitAmount <= 0 ? 0.0 : spentAmount / budget.limitAmount;
    final isOver = spentAmount > budget.limitAmount;
    final percent = (ratio * 100).round();
    final deltaAmount = (budget.limitAmount - spentAmount).abs();
    final deltaText = isOver
        ? '${formatNaira(deltaAmount, symbol: currencySymbol)} over'
        : '${formatNaira(deltaAmount, symbol: currencySymbol)} left';
    final barColor = isOver ? AppColors.expense : AppColors.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CategoryBadge(
                icon: budget.icon,
                color: budget.color,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.categoryName,
                      style: textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatNaira(spentAmount, symbol: currencySymbol)} / ${formatNaira(budget.limitAmount, symbol: currencySymbol)}',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: AppColors.text2),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: AppSpace.xs,
                  ),
                ),
                child: Text(
                  'Edit',
                  style:
                      textTheme.labelLarge?.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: AppColors.muted,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$percent% used',
                style: textTheme.labelSmall?.copyWith(color: AppColors.text2),
              ),
              Text(
                deltaText,
                style: textTheme.labelSmall?.copyWith(
                  color: isOver ? AppColors.expense : AppColors.text2,
                  fontWeight: isOver ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
