import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({
    super.key,
    required this.transactionId,
    required this.onBack,
    required this.onEdit,
  });

  final String transactionId;
  final VoidCallback onBack;
  final ValueChanged<TransactionItem> onEdit;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionItem item,
  ) async {
    final textTheme = Theme.of(context).textTheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          title: Text('Delete transaction?', style: textTheme.titleLarge),
          content: Text(
            'Remove "${item.title}" from your records? This cannot be undone.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.text2),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: textTheme.labelLarge?.copyWith(color: AppColors.text2),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                'Delete',
                style: textTheme.labelLarge?.copyWith(color: AppColors.expense),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      ref.read(financeProvider.notifier).deleteTransaction(item.id);
      onBack();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);
    final textTheme = Theme.of(context).textTheme;
    final symbol = state.settings.currencySymbol;

    TransactionItem? item;
    for (final tx in state.transactions) {
      if (tx.id == transactionId) {
        item = tx;
        break;
      }
    }

    if (item == null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          ),
          title: Text('Transaction Details', style: textTheme.titleLarge),
        ),
        body: Center(
          child: Text(
            'Transaction not found.',
            style: textTheme.bodyLarge?.copyWith(color: AppColors.text2),
          ),
        ),
      );
    }

    final tx = item;
    final isIncome = tx.type == TransactionType.income;
    final typeLabel = isIncome ? 'Income' : 'Expense';
    final amountPrefix = isIncome ? '+' : '-';
    final amountColor = isIncome ? AppColors.income : AppColors.expense;
    final badgeBg = isIncome ? AppColors.incomeSoft : AppColors.expenseSoft;
    final formattedDateTime =
        DateFormat('d MMM yyyy · HH:mm').format(tx.dateTime);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
        ),
        title: Text(
          'Transaction Details',
          style: textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpace.sm),
                      CategoryBadge(
                        icon: tx.categoryIcon,
                        color: tx.categoryColor,
                        size: 68,
                        iconSize: 32,
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        tx.title,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        '$amountPrefix${formatNaira(tx.amount, symbol: symbol)}',
                        style: textTheme.displayLarge?.copyWith(
                          color: amountColor,
                          fontSize: 34,
                        ),
                      ),
                      const SizedBox(height: AppSpace.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.md + 2,
                          vertical: AppSpace.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          typeLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: amountColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),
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
                              'Details',
                              style: textTheme.labelLarge,
                            ),
                            const SizedBox(height: AppSpace.lg),
                            _DetailMetaRow(
                              label: 'Category',
                              value: tx.categoryName,
                            ),
                            const SizedBox(height: AppSpace.md),
                            _DetailMetaRow(
                              label: 'Date & time',
                              value: formattedDateTime,
                            ),
                            const SizedBox(height: AppSpace.md),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Notes',
                                  style: textTheme.bodyMedium
                                      ?.copyWith(color: AppColors.text2),
                                ),
                                const SizedBox(width: AppSpace.lg),
                                Expanded(
                                  child: Text(
                                    tx.note ?? 'No notes',
                                    textAlign: TextAlign.right,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: tx.note == null
                                          ? AppColors.text3
                                          : AppColors.ink,
                                      fontWeight: tx.note == null
                                          ? FontWeight.w400
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => onEdit(tx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(
                          'Edit',
                          style: textTheme.labelLarge
                              ?.copyWith(color: AppColors.surface),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmDelete(context, ref, tx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.expense,
                          side: const BorderSide(color: AppColors.border),
                          backgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text(
                          'Delete',
                          style: textTheme.labelLarge
                              ?.copyWith(color: AppColors.expense),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailMetaRow extends StatelessWidget {
  const _DetailMetaRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.text2),
        ),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
