import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.iconSize = 20,
    this.isSelected = false,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final softBg = color.withValues(alpha: 0.14);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: softBg,
        shape: BoxShape.circle,
        border:
            isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize,
        color: color,
      ),
    );
  }
}
