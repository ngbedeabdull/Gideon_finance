import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({
    super.key,
    required this.onSelectTransaction,
    required this.onAddTransaction,
  });

  final ValueChanged<TransactionItem> onSelectTransaction;
  final VoidCallback onAddTransaction;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(financeProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatGroupHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final target = DateTime(date.year, date.month, date.day);
    final formattedDate = DateFormat('EEE, d MMM').format(date);

    if (target == today) return 'Today · $formattedDate';
    if (target == yesterday) return 'Yesterday · $formattedDate';
    return formattedDate;
  }

  double _groupNetTotal(List<TransactionItem> items) {
    return items.fold(0.0, (sum, item) {
      return item.type == TransactionType.income
          ? sum + item.amount
          : sum - item.amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeProvider);
    final notifier = ref.read(financeProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final symbol = state.settings.currencySymbol;
    final items = state.filteredTransactions;

    final groupedEntries = <String, List<TransactionItem>>{};
    for (final item in items) {
      final key = DateFormat('yyyy-MM-dd').format(item.dateTime);
      groupedEntries.putIfAbsent(key, () => []).add(item);
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Transactions',
                      style: textTheme.headlineMedium,
                    ),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime(2026, 12, 2),
                          firstDate: DateTime(2024, 1, 1),
                          lastDate: DateTime(2028, 12, 31),
                        );
                        if (picked != null) {
                          final key = DateFormat('yyyy-MM').format(picked);
                          notifier.setSelectedMonthKey(key);
                        }
                      },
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
                          Icons.calendar_month_outlined,
                          color: AppColors.ink,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                TextField(
                  controller: _searchController,
                  onChanged: notifier.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Search transactions',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.text2,
                      size: 20,
                    ),
                    suffixIcon: state.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              notifier.setSearchQuery('');
                            },
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'All',
                        selected: state.filterType == TransactionFilterType.all,
                        onTap: () =>
                            notifier.setFilterType(TransactionFilterType.all),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      _FilterPill(
                        label: 'Expenses',
                        selected:
                            state.filterType == TransactionFilterType.expenses,
                        onTap: () => notifier
                            .setFilterType(TransactionFilterType.expenses),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      _FilterPill(
                        label: 'Income',
                        selected:
                            state.filterType == TransactionFilterType.income,
                        onTap: () => notifier
                            .setFilterType(TransactionFilterType.income),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      _MonthDropdownPill(
                        selectedMonthKey: state.selectedMonthKey,
                        onChanged: notifier.setSelectedMonthKey,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? _EmptyTransactionsView(
                    onAddTransaction: widget.onAddTransaction)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      AppSpace.xs,
                      AppSpace.lg,
                      AppSpace.xxl * 2.5,
                    ),
                    itemCount: groupedEntries.length,
                    itemBuilder: (context, index) {
                      final groupList = groupedEntries.values.elementAt(index);
                      final firstDate = groupList.first.dateTime;
                      final netTotal = _groupNetTotal(groupList);
                      final netPrefix = netTotal >= 0 ? '+' : '-';
                      final netColor =
                          netTotal >= 0 ? AppColors.income : AppColors.expense;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatGroupHeader(firstDate),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.text2,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '$netPrefix${formatNaira(netTotal, symbol: symbol)}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: netColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.sm),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  for (var i = 0;
                                      i < groupList.length;
                                      i++) ...[
                                    _TransactionListRow(
                                      item: groupList[i],
                                      currencySymbol: symbol,
                                      onTap: () => widget
                                          .onSelectTransaction(groupList[i]),
                                    ),
                                    if (i < groupList.length - 1)
                                      const Divider(
                                          indent: AppSpace.lg,
                                          endIndent: AppSpace.lg),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.sm + 2,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: textTheme.labelLarge?.copyWith(
            color: selected ? AppColors.surface : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _MonthDropdownPill extends StatelessWidget {
  const _MonthDropdownPill({
    required this.selectedMonthKey,
    required this.onChanged,
  });

  final String selectedMonthKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md + 2,
        vertical: AppSpace.xs + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedMonthKey,
          isDense: true,
          icon: const Icon(Icons.keyboard_arrow_down,
              size: 18, color: AppColors.ink),
          style: textTheme.labelLarge,
          items: const [
            DropdownMenuItem(value: '2026-12', child: Text('Dec')),
            DropdownMenuItem(value: '2026-11', child: Text('Nov')),
            DropdownMenuItem(value: 'ALL', child: Text('All')),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

class _TransactionListRow extends StatelessWidget {
  const _TransactionListRow({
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

class _EmptyTransactionsView extends StatelessWidget {
  const _EmptyTransactionsView({required this.onAddTransaction});

  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Text(
              'No transactions yet',
              style: textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Tap + to record your first income or expense. It only takes a few seconds.',
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: AppColors.text2),
            ),
            const SizedBox(height: AppSpace.xl),
            ElevatedButton.icon(
              onPressed: onAddTransaction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.xl,
                  vertical: AppSpace.md + 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              icon: const Icon(Icons.add, size: 20),
              label: Text(
                'Add transaction',
                style: textTheme.labelLarge?.copyWith(color: AppColors.surface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
