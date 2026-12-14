import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'models/finance_models.dart';
import 'state/finance_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: GideonFinanceApp(),
    ),
  );
}

class GideonFinanceApp extends ConsumerWidget {
  const GideonFinanceApp({super.key});

  ThemeMode _resolveThemeMode(AppThemePreference pref) {
    return switch (pref) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themePref = ref.watch(
      financeProvider.select((s) => s.settings.themePreference),
    );

    return MaterialApp(
      title: 'Gideon Finance',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.lightTheme,
      themeMode: _resolveThemeMode(themePref),
      home: const GideonFinanceHome(),
    );
  }
}
