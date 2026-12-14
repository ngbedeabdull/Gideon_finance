import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class AddEditTransactionScreen extends ConsumerStatefulWidget {
  const AddEditTransactionScreen({
    super.key,
    this.existingTransaction,
    required this.onClose,
    required this.onSaved,
  });

  final TransactionItem? existingTransaction;
  final VoidCallback onClose;
  final VoidCallback onSaved;

  @override
  ConsumerState<AddEditTransactionScreen> createState() =>
      _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState
    extends ConsumerState<AddEditTransactionScreen> {
  late TransactionType _type;
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late DateTime _selectedDateTime;
  CategoryItem? _selectedCategory;

  String? _amountError;
  String? _titleError;
  String? _categoryError;

  bool get _isEditing => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    final categories = ref.read(financeProvider).categories;

    _type = existing?.type ?? TransactionType.expense;
    _amountController = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(0) : '',
    );
    _titleController = TextEditingController(text: existing?.title ?? '');
    _notesController = TextEditingController(text: existing?.note ?? '');
    _selectedDateTime = existing?.dateTime ?? DateTime.now();

    if (existing != null) {
      for (final cat in categories) {
        if (cat.name == existing.categoryName) {
          _selectedCategory = cat;
          break;
        }
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void _handleSave() {
    final rawAmount = _amountController.text.replaceAll(',', '').trim();
    final parsedAmount = double.tryParse(rawAmount);
    final title = _titleController.text.trim();

    String? nextAmountError;
    String? nextTitleError;
    String? nextCategoryError;

    if (parsedAmount == null || parsedAmount <= 0) {
      nextAmountError = 'Please enter a valid amount';
    }
    if (title.isEmpty) {
      nextTitleError = 'Please enter a title';
    }
    if (_selectedCategory == null) {
      nextCategoryError = 'Please select a category';
    }

    setState(() {
      _amountError = nextAmountError;
      _titleError = nextTitleError;
      _categoryError = nextCategoryError;
    });

    if (nextAmountError != null ||
        nextTitleError != null ||
        nextCategoryError != null) {
      return;
    }

    final notifier = ref.read(financeProvider.notifier);
    final category = _selectedCategory!;
    final notesText = _notesController.text.trim();

    if (_isEditing) {
      final original = widget.existingTransaction!;
      notifier.updateTransaction(
        original.copyWith(
          title: title,
          amount: parsedAmount!,
          type: _type,
          categoryName: category.name,
          categoryColor: category.color,
          categoryIcon: category.icon,
          dateTime: _selectedDateTime,
          note: notesText.isEmpty ? null : notesText,
        ),
      );
    } else {
      notifier.addTransaction(
        title: title,
        amount: parsedAmount!,
        type: _type,
        category: category,
        dateTime: _selectedDateTime,
        note: notesText.isEmpty ? null : notesText,
      );
    }

    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeProvider);
    final textTheme = Theme.of(context).textTheme;
    final symbol = state.settings.currencySymbol;
    final visibleCategories =
        state.categories.where((cat) => cat.type == _type).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: widget.onClose,
          icon: const Icon(Icons.close, color: AppColors.ink),
        ),
        title: Text(
          _isEditing ? 'Edit transaction' : 'Add transaction',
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpace.xs),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _TypeToggleButton(
                                label: 'Expense',
                                selected: _type == TransactionType.expense,
                                onTap: () {
                                  setState(() {
                                    _type = TransactionType.expense;
                                    if (_selectedCategory?.type !=
                                        TransactionType.expense) {
                                      _selectedCategory = null;
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: AppSpace.xs),
                            Expanded(
                              child: _TypeToggleButton(
                                label: 'Income',
                                selected: _type == TransactionType.income,
                                onTap: () {
                                  setState(() {
                                    _type = TransactionType.income;
                                    if (_selectedCategory?.type !=
                                        TransactionType.income) {
                                      _selectedCategory = null;
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      Center(
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  symbol,
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: _amountError != null
                                        ? AppColors.expense
                                        : AppColors.text2,
                                  ),
                                ),
                                const SizedBox(width: AppSpace.xs),
                                IntrinsicWidth(
                                  child: TextField(
                                    controller: _amountController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    textAlign: TextAlign.center,
                                    onChanged: (_) {
                                      if (_amountError != null) {
                                        setState(() => _amountError = null);
                                      }
                                    },
                                    style: textTheme.displayLarge?.copyWith(
                                      fontSize: 40,
                                      color: _amountError != null
                                          ? AppColors.expense
                                          : AppColors.ink,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '0',
                                      hintStyle:
                                          textTheme.displayLarge?.copyWith(
                                        fontSize: 40,
                                        color: AppColors.text3,
                                      ),
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      errorBorder: InputBorder.none,
                                      focusedErrorBorder: InputBorder.none,
                                      fillColor: Colors.transparent,
                                      filled: false,
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_amountError != null) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                _amountError!,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.expense,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      Text('Title', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpace.sm),
                      TextField(
                        controller: _titleController,
                        onChanged: (_) {
                          if (_titleError != null) {
                            setState(() => _titleError = null);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'e.g., Groceries, Rent, Salary',
                          errorText: _titleError,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text('Category', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpace.sm),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: visibleCategories.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: AppSpace.sm,
                          mainAxisSpacing: AppSpace.sm,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (context, index) {
                          final cat = visibleCategories[index];
                          final isSelected = _selectedCategory?.id == cat.id;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedCategory = cat;
                                _categoryError = null;
                              });
                            },
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpace.xs + 2),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primarySoft
                                        .withValues(alpha: 0.45)
                                    : AppColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(
                                  color: _categoryError != null && !isSelected
                                      ? AppColors.expense
                                      : isSelected
                                          ? AppColors.primary
                                          : AppColors.border,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CategoryBadge(
                                    icon: cat.icon,
                                    color: cat.color,
                                    size: 36,
                                    iconSize: 18,
                                    isSelected: isSelected,
                                  ),
                                  const SizedBox(height: AppSpace.xs),
                                  Text(
                                    cat.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.ink,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      if (_categoryError != null) ...[
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          _categoryError!,
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.expense,
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpace.lg),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Date', style: textTheme.labelLarge),
                                const SizedBox(height: AppSpace.sm),
                                InkWell(
                                  onTap: _pickDate,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpace.md,
                                      vertical: AppSpace.md + 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.calendar_today_outlined,
                                          size: 16,
                                          color: AppColors.text2,
                                        ),
                                        const SizedBox(width: AppSpace.sm),
                                        Text(
                                          DateFormat('d MMM yyyy')
                                              .format(_selectedDateTime),
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: AppColors.ink,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Time', style: textTheme.labelLarge),
                                const SizedBox(height: AppSpace.sm),
                                InkWell(
                                  onTap: _pickTime,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpace.md,
                                      vertical: AppSpace.md + 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius:
                                          BorderRadius.circular(AppRadius.md),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.access_time,
                                          size: 16,
                                          color: AppColors.text2,
                                        ),
                                        const SizedBox(width: AppSpace.sm),
                                        Text(
                                          DateFormat('HH:mm')
                                              .format(_selectedDateTime),
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: AppColors.ink,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Text('Notes (optional)', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpace.sm),
                      TextField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Add a short note...',
                        ),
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
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(
                    _isEditing ? 'Update transaction' : 'Save transaction',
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

class _TypeToggleButton extends StatelessWidget {
  const _TypeToggleButton({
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
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.sm + 2),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: textTheme.labelLarge?.copyWith(
            color: selected ? AppColors.primaryDark : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
