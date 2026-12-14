import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class FilterTransactionsScreen extends ConsumerStatefulWidget {
  const FilterTransactionsScreen({
    super.key,
    required this.onClose,
    required this.onApply,
  });

  final VoidCallback onClose;
  final VoidCallback onApply;

  @override
  ConsumerState<FilterTransactionsScreen> createState() =>
      _FilterTransactionsScreenState();
}

class _FilterTransactionsScreenState
    extends ConsumerState<FilterTransactionsScreen> {
  late TransactionFilterType _selectedType;
  late String _selectedMonthKey;
  String? _selectedCategoryName;

  @override
  void initState() {
    super.initState();
    final current = ref.read(financeProvider);
    _selectedType = current.filterType;
    _selectedMonthKey = current.selectedMonthKey;
  }

  void _resetFilters() {
    setState(() {
      _selectedType = TransactionFilterType.all;
      _selectedMonthKey = 'ALL';
      _selectedCategoryName = null;
    });
  }

  void _applyFilters() {
    final notifier = ref.read(financeProvider.notifier);
    notifier.setFilterType(_selectedType);
    notifier.setSelectedMonthKey(_selectedMonthKey);
    notifier.setSearchQuery(_selectedCategoryName ?? '');
    widget.onApply();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: widget.onClose,
          icon: const Icon(Icons.close, color: AppColors.ink),
        ),
        title: Text('Filter Transactions', style: textTheme.titleLarge),
        actions: [
          TextButton(
            onPressed: _resetFilters,
            child: Text(
              'Reset',
              style: textTheme.labelLarge?.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Type', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpace.md),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          _ChoicePill(
                            label: 'All',
                            selected:
                                _selectedType == TransactionFilterType.all,
                            onTap: () => setState(
                              () => _selectedType = TransactionFilterType.all,
                            ),
                          ),
                          _ChoicePill(
                            label: 'Expenses',
                            selected:
                                _selectedType == TransactionFilterType.expenses,
                            onTap: () => setState(
                              () => _selectedType =
                                  TransactionFilterType.expenses,
                            ),
                          ),
                          _ChoicePill(
                            label: 'Income',
                            selected:
                                _selectedType == TransactionFilterType.income,
                            onTap: () => setState(
                              () =>
                                  _selectedType = TransactionFilterType.income,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xl),
                      Text('Month', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpace.md),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          _ChoicePill(
                            label: 'December 2026',
                            selected: _selectedMonthKey == '2026-12',
                            onTap: () =>
                                setState(() => _selectedMonthKey = '2026-12'),
                          ),
                          _ChoicePill(
                            label: 'November 2026',
                            selected: _selectedMonthKey == '2026-11',
                            onTap: () =>
                                setState(() => _selectedMonthKey = '2026-11'),
                          ),
                          _ChoicePill(
                            label: 'All months',
                            selected: _selectedMonthKey == 'ALL',
                            onTap: () =>
                                setState(() => _selectedMonthKey = 'ALL'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xl),
                      Text('Category', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpace.md),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          for (final category in state.categories)
                            _CategoryFilterChip(
                              name: category.name,
                              icon: category.icon,
                              color: category.color,
                              selected: _selectedCategoryName == category.name,
                              onTap: () {
                                setState(() {
                                  _selectedCategoryName =
                                      _selectedCategoryName == category.name
                                          ? null
                                          : category.name;
                                });
                              },
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _applyFilters,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(
                    'Apply filters',
                    style: textTheme.labelLarge
                        ?.copyWith(color: AppColors.surface),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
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
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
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

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.name,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final Color color;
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
          horizontal: AppSpace.md,
          vertical: AppSpace.xs + 3,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CategoryBadge(
              icon: icon,
              color: color,
              size: 24,
              iconSize: 14,
            ),
            const SizedBox(width: AppSpace.sm),
            Text(
              name,
              style: textTheme.labelLarge?.copyWith(
                color: selected ? AppColors.primaryDark : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
