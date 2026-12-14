import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF115E59);
  static const Color primarySoft = Color(0xFFCCFBF1);

  static const Color income = Color(0xFF16A34A);
  static const Color incomeSoft = Color(0xFFDCFCE7);
  static const Color expense = Color(0xFFDC2626);
  static const Color expenseSoft = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);

  static const Color ink = Color(0xFF0F172A);
  static const Color text2 = Color(0xFF64748B);
  static const Color text3 = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color bg = Color(0xFFF8FAFC);
  static const Color muted = Color(0xFFF1F5F9);
}

abstract final class AppSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 999;
}

enum AppCategory {
  food('Food', Color(0xFFF97316), Icons.fastfood_outlined),
  transport('Transport', Color(0xFF3B82F6), Icons.directions_car_outlined),
  shopping('Shopping', Color(0xFFEC4899), Icons.shopping_bag_outlined),
  bills('Bills', Color(0xFF8B5CF6), Icons.receipt_long_outlined),
  health('Health', Color(0xFF06B6D4), Icons.medical_services_outlined),
  entertainment('Entertainment', Color(0xFFEAB308), Icons.movie_outlined),
  education('Education', Color(0xFF6366F1), Icons.school_outlined),
  salary('Salary', Color(0xFF16A34A), Icons.payments_outlined),
  freelance('Freelance', Color(0xFF0EA5E9), Icons.laptop_mac_outlined),
  gifts('Gifts', Color(0xFFF43F5E), Icons.card_giftcard_outlined),
  other('Other', Color(0xFF64748B), Icons.more_horiz);

  const AppCategory(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;

  Color get softBadgeColor => color.withValues(alpha: 0.14);
}
