import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

enum TransactionType {
  expense,
  income,
}

enum WeekStartDay {
  monday('Monday'),
  sunday('Sunday');

  const WeekStartDay(this.label);
  final String label;
}

enum AppThemePreference {
  system('System'),
  light('Light'),
  dark('Dark');

  const AppThemePreference(this.label);
  final String label;
}

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    required this.icon,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final TransactionType type;
  final Color color;
  final IconData icon;
  final bool isCustom;

  Color get softBadgeColor => color.withValues(alpha: 0.14);

  CategoryItem copyWith({
    String? id,
    String? name,
    TransactionType? type,
    Color? color,
    IconData? icon,
    bool? isCustom,
  }) {
    return CategoryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.dateTime,
    this.note,
  });

  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final String categoryName;
  final Color categoryColor;
  final IconData categoryIcon;
  final DateTime dateTime;
  final String? note;

  Color get softBadgeColor => categoryColor.withValues(alpha: 0.14);

  TransactionItem copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? categoryName,
    Color? categoryColor,
    IconData? categoryIcon,
    DateTime? dateTime,
    String? note,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryName: categoryName ?? this.categoryName,
      categoryColor: categoryColor ?? this.categoryColor,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
    );
  }
}

class CategoryBudget {
  const CategoryBudget({
    required this.categoryName,
    required this.limitAmount,
    required this.color,
    required this.icon,
  });

  final String categoryName;
  final double limitAmount;
  final Color color;
  final IconData icon;

  Color get softBadgeColor => color.withValues(alpha: 0.14);

  CategoryBudget copyWith({
    String? categoryName,
    double? limitAmount,
    Color? color,
    IconData? icon,
  }) {
    return CategoryBudget(
      categoryName: categoryName ?? this.categoryName,
      limitAmount: limitAmount ?? this.limitAmount,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }
}

class MonthlySummaryBar {
  const MonthlySummaryBar({
    required this.monthLabel,
    required this.incomeThousands,
    required this.expensesThousands,
  });

  final String monthLabel;
  final double incomeThousands;
  final double expensesThousands;
}

class UserSettings {
  const UserSettings({
    this.userName = 'Gideon',
    this.currencyCode = 'NGN',
    this.currencySymbol = '₦',
    this.themePreference = AppThemePreference.system,
    this.weekStartsOn = WeekStartDay.monday,
    this.appVersion = '1.0.0',
    this.sourceCodeUrl = 'https://github.com',
  });

  final String userName;
  final String currencyCode;
  final String currencySymbol;
  final AppThemePreference themePreference;
  final WeekStartDay weekStartsOn;
  final String appVersion;
  final String sourceCodeUrl;

  String get initials {
    final parts = userName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'GI';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get currencyDisplay => '$currencyCode ($currencySymbol)';

  UserSettings copyWith({
    String? userName,
    String? currencyCode,
    String? currencySymbol,
    AppThemePreference? themePreference,
    WeekStartDay? weekStartsOn,
    String? appVersion,
    String? sourceCodeUrl,
  }) {
    return UserSettings(
      userName: userName ?? this.userName,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      themePreference: themePreference ?? this.themePreference,
      weekStartsOn: weekStartsOn ?? this.weekStartsOn,
      appVersion: appVersion ?? this.appVersion,
      sourceCodeUrl: sourceCodeUrl ?? this.sourceCodeUrl,
    );
  }
}

abstract final class DefaultCategories {
  static const List<CategoryItem> initial = [
    CategoryItem(
      id: 'cat_food',
      name: 'Food',
      type: TransactionType.expense,
      color: Color(0xFFF97316),
      icon: Icons.fastfood_outlined,
    ),
    CategoryItem(
      id: 'cat_transport',
      name: 'Transport',
      type: TransactionType.expense,
      color: Color(0xFF3B82F6),
      icon: Icons.directions_car_outlined,
    ),
    CategoryItem(
      id: 'cat_shopping',
      name: 'Shopping',
      type: TransactionType.expense,
      color: Color(0xFFEC4899),
      icon: Icons.shopping_bag_outlined,
    ),
    CategoryItem(
      id: 'cat_bills',
      name: 'Bills',
      type: TransactionType.expense,
      color: Color(0xFF8B5CF6),
      icon: Icons.receipt_long_outlined,
    ),
    CategoryItem(
      id: 'cat_health',
      name: 'Health',
      type: TransactionType.expense,
      color: Color(0xFF06B6D4),
      icon: Icons.medical_services_outlined,
    ),
    CategoryItem(
      id: 'cat_entertainment',
      name: 'Entertainment',
      type: TransactionType.expense,
      color: Color(0xFFEAB308),
      icon: Icons.movie_outlined,
    ),
    CategoryItem(
      id: 'cat_education',
      name: 'Education',
      type: TransactionType.expense,
      color: Color(0xFF6366F1),
      icon: Icons.school_outlined,
    ),
    CategoryItem(
      id: 'cat_salary',
      name: 'Salary',
      type: TransactionType.income,
      color: AppColors.income,
      icon: Icons.payments_outlined,
    ),
    CategoryItem(
      id: 'cat_freelance',
      name: 'Freelance',
      type: TransactionType.income,
      color: Color(0xFF0EA5E9),
      icon: Icons.laptop_mac_outlined,
    ),
    CategoryItem(
      id: 'cat_gifts',
      name: 'Gifts',
      type: TransactionType.income,
      color: Color(0xFFF43F5E),
      icon: Icons.card_giftcard_outlined,
    ),
  ];
}
