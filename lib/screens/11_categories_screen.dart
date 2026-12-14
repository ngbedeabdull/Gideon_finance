import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';
import '../widgets/category_badge.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  TransactionType _selectedType = TransactionType.expense;

  static const List<Color> _palette = [
    Color(0xFFF97316),
    Color(0xFF3B82F6),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFFEAB308),
    Color(0xFF6366F1),
    AppColors.income,
    Color(0xFF0EA5E9),
    Color(0xFFF43F5E),
  ];

  static const List<IconData> _iconChoices = [
    Icons.fastfood_outlined,
    Icons.directions_car_outlined,
    Icons.shopping_bag_outlined,
    Icons.receipt_long_outlined,
    Icons.medical_services_outlined,
    Icons.movie_outlined,
    Icons.school_outlined,
    Icons.payments_outlined,
    Icons.laptop_mac_outlined,
    Icons.card_giftcard_outlined,
    Icons.home_outlined,
    Icons.pets_outlined,
  ];

  Future<void> _showAddCategoryDialog() async {
    final textTheme = Theme.of(context).textTheme;
    final nameController = TextEditingController();
    TransactionType modalType = _selectedType;
    Color selectedColor = _palette.first;
    IconData selectedIcon = _iconChoices.first;
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              title: Text('Add category', style: textTheme.titleLarge),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Name', style: textTheme.labelLarge),
                    const SizedBox(height: AppSpace.sm),
                    TextField(
                      controller: nameController,
                      onChanged: (_) {
                        if (errorText != null) {
                          setModalState(() => errorText = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'e.g., Gym, Subscriptions',
                        errorText: errorText,
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Text('Type', style: textTheme.labelLarge),
                    const SizedBox(height: AppSpace.sm),
                    Row(
                      children: [
                        Expanded(
                          child: _TypeChoiceButton(
                            label: 'Expense',
                            selected: modalType == TransactionType.expense,
                            onTap: () => setModalState(
                              () => modalType = TransactionType.expense,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: _TypeChoiceButton(
                            label: 'Income',
                            selected: modalType == TransactionType.income,
                            onTap: () => setModalState(
                              () => modalType = TransactionType.income,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Text('Color', style: textTheme.labelLarge),
                    const SizedBox(height: AppSpace.sm),
                    Wrap(
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      children: [
                        for (final color in _palette)
                          InkWell(
                            onTap: () =>
                                setModalState(() => selectedColor = color),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: selectedColor == color
                                    ? Border.all(
                                        color: AppColors.ink,
                                        width: 2.5,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Text('Icon', style: textTheme.labelLarge),
                    const SizedBox(height: AppSpace.sm),
                    Wrap(
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      children: [
                        for (final icon in _iconChoices)
                          InkWell(
                            onTap: () =>
                                setModalState(() => selectedIcon = icon),
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: selectedIcon == icon
                                    ? AppColors.primarySoft
                                    : AppColors.muted,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.sm),
                                border: selectedIcon == icon
                                    ? Border.all(color: AppColors.primary)
                                    : null,
                              ),
                              child: Icon(
                                icon,
                                size: 18,
                                color: selectedIcon == icon
                                    ? AppColors.primaryDark
                                    : AppColors.ink,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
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
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      setModalState(
                        () => errorText = 'Please enter a category name',
                      );
                      return;
                    }
                    ref.read(financeProvider.notifier).addCategory(
                          name: name,
                          type: modalType,
                          color: selectedColor,
                          icon: selectedIcon,
                        );
                    setState(() => _selectedType = modalType);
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

    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeProvider);
    final textTheme = Theme.of(context).textTheme;
    final filteredCategories =
        state.categories.where((c) => c.type == _selectedType).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: widget.onBack,
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
        ),
        title: Text('Categories', style: textTheme.titleLarge),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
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
                      child: _CategoryTypeTab(
                        label: 'Expense',
                        selected: _selectedType == TransactionType.expense,
                        onTap: () => setState(
                          () => _selectedType = TransactionType.expense,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.xs),
                    Expanded(
                      child: _CategoryTypeTab(
                        label: 'Income',
                        selected: _selectedType == TransactionType.income,
                        onTap: () => setState(
                          () => _selectedType = TransactionType.income,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ListView.separated(
                    itemCount: filteredCategories.length,
                    separatorBuilder: (_, __) => const Divider(
                      indent: AppSpace.lg,
                      endIndent: AppSpace.lg,
                    ),
                    itemBuilder: (context, index) {
                      final cat = filteredCategories[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.lg,
                          vertical: AppSpace.md + 2,
                        ),
                        child: Row(
                          children: [
                            CategoryBadge(
                              icon: cat.icon,
                              color: cat.color,
                            ),
                            const SizedBox(width: AppSpace.md),
                            Expanded(
                              child: Text(
                                cat.name,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.text3,
                              size: 20,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _showAddCategoryDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 20),
                  label: Text(
                    'Add category',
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

class _CategoryTypeTab extends StatelessWidget {
  const _CategoryTypeTab({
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

class _TypeChoiceButton extends StatelessWidget {
  const _TypeChoiceButton({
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
        padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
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
