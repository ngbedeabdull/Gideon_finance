import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class AppBottomShell extends StatelessWidget {
  const AppBottomShell({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onAddPressed,
    required this.child,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onAddPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _NavTabButton(
                        label: 'Home',
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home,
                        isSelected: currentIndex == 0,
                        textTheme: textTheme,
                        onTap: () => onSelectTab(0),
                      ),
                    ),
                    Expanded(
                      child: _NavTabButton(
                        label: 'Transactions',
                        icon: Icons.format_list_bulleted,
                        activeIcon: Icons.format_list_bulleted,
                        isSelected: currentIndex == 1,
                        textTheme: textTheme,
                        onTap: () => onSelectTab(1),
                      ),
                    ),
                    const SizedBox(width: 72),
                    Expanded(
                      child: _NavTabButton(
                        label: 'Budgets',
                        icon: Icons.account_balance_wallet_outlined,
                        activeIcon: Icons.account_balance_wallet,
                        isSelected: currentIndex == 2,
                        textTheme: textTheme,
                        onTap: () => onSelectTab(2),
                      ),
                    ),
                    Expanded(
                      child: _NavTabButton(
                        label: 'Insights',
                        icon: Icons.pie_chart_outline,
                        activeIcon: Icons.pie_chart,
                        isSelected: currentIndex == 3,
                        textTheme: textTheme,
                        onTap: () => onSelectTab(3),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: -18,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      elevation: 2,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onAddPressed,
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(
                            Icons.add,
                            color: AppColors.surface,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.textTheme,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.text2;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? activeIcon : icon,
            size: 22,
            color: color,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
