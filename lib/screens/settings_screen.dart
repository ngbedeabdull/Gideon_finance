import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../models/finance_models.dart';
import '../state/finance_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    super.key,
    required this.onBack,
    required this.onOpenCategories,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenCategories;

  Future<void> _showThemePicker(
    BuildContext context,
    WidgetRef ref,
    AppThemePreference current,
  ) async {
    final textTheme = Theme.of(context).textTheme;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme', style: textTheme.titleLarge),
                const SizedBox(height: AppSpace.md),
                for (final pref in AppThemePreference.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(pref.label, style: textTheme.bodyLarge),
                    trailing: current == pref
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      ref
                          .read(financeProvider.notifier)
                          .updateThemePreference(pref);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showWeekStartPicker(
    BuildContext context,
    WidgetRef ref,
    WeekStartDay current,
  ) async {
    final textTheme = Theme.of(context).textTheme;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Week starts on', style: textTheme.titleLarge),
                const SizedBox(height: AppSpace.md),
                for (final day in WeekStartDay.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(day.label, style: textTheme.bodyLarge),
                    trailing: current == day
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      ref
                          .read(financeProvider.notifier)
                          .updateWeekStartDay(day);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);
    final textTheme = Theme.of(context).textTheme;
    final settings = state.settings;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
        ),
        title: Text('Settings', style: textTheme.titleLarge),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpace.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        settings.initials,
                        style: textTheme.titleLarge?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.userName,
                            style: textTheme.titleLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Personal finance · Local storage',
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.text2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(
                'Preferences',
                style: textTheme.labelLarge?.copyWith(color: AppColors.text2),
              ),
              const SizedBox(height: AppSpace.sm),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.attach_money,
                      title: 'Currency',
                      trailingText: settings.currencyDisplay,
                      showChevron: false,
                      onTap: () {},
                    ),
                    const Divider(indent: AppSpace.lg, endIndent: AppSpace.lg),
                    _SettingsRow(
                      icon: Icons.dark_mode_outlined,
                      title: 'Theme',
                      trailingText: settings.themePreference.label,
                      showChevron: true,
                      onTap: () => _showThemePicker(
                        context,
                        ref,
                        settings.themePreference,
                      ),
                    ),
                    const Divider(indent: AppSpace.lg, endIndent: AppSpace.lg),
                    _SettingsRow(
                      icon: Icons.calendar_today_outlined,
                      title: 'Week starts on',
                      trailingText: settings.weekStartsOn.label,
                      showChevron: true,
                      onTap: () => _showWeekStartPicker(
                        context,
                        ref,
                        settings.weekStartsOn,
                      ),
                    ),
                    const Divider(indent: AppSpace.lg, endIndent: AppSpace.lg),
                    _SettingsRow(
                      icon: Icons.sell_outlined,
                      title: 'Categories',
                      showChevron: true,
                      onTap: onOpenCategories,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              Text(
                'About',
                style: textTheme.labelLarge?.copyWith(color: AppColors.text2),
              ),
              const SizedBox(height: AppSpace.sm),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _SettingsRow(
                      icon: Icons.info_outline,
                      title: 'Version',
                      trailingText: settings.appVersion,
                      showChevron: false,
                      onTap: () {},
                    ),
                    const Divider(indent: AppSpace.lg, endIndent: AppSpace.lg),
                    _SettingsRow(
                      icon: Icons.code,
                      title: 'Source code',
                      showChevron: true,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Repository: ${settings.sourceCodeUrl}',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.trailingText,
    required this.showChevron,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? trailingText;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md + 4,
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: AppColors.ink),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Text(
                title,
                style:
                    textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.text2),
              ),
              if (showChevron) const SizedBox(width: AppSpace.xs),
            ],
            if (showChevron)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppColors.text3,
              ),
          ],
        ),
      ),
    );
  }
}
