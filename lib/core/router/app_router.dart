import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/finance_models.dart';
import '../../screens/01_dashboard_screen.dart';
import '../../screens/02_transactions_screen.dart';
import '../../screens/03_transaction_details_screen.dart';
import '../../screens/05_add_edit_transaction_screen.dart';
import '../../screens/07_budgets_screen.dart';
import '../../screens/09_insights_screen.dart';
import '../../screens/11_categories_screen.dart';
import '../../screens/settings_screen.dart';
import '../../widgets/app_bottom_shell.dart';

class GideonFinanceHome extends ConsumerStatefulWidget {
  const GideonFinanceHome({super.key});

  @override
  ConsumerState<GideonFinanceHome> createState() => _GideonFinanceHomeState();
}

class _GideonFinanceHomeState extends ConsumerState<GideonFinanceHome> {
  int _tabIndex = 0;

  void _openAddTransaction({TransactionItem? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (routeContext) {
          return AddEditTransactionScreen(
            existingTransaction: existing,
            onClose: () => Navigator.of(routeContext).pop(),
            onSaved: () => Navigator.of(routeContext).pop(),
          );
        },
      ),
    );
  }

  void _openTransactionDetails(TransactionItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          return TransactionDetailsScreen(
            transactionId: item.id,
            onBack: () => Navigator.of(routeContext).pop(),
            onEdit: (txToEdit) {
              Navigator.of(routeContext).pop();
              _openAddTransaction(existing: txToEdit);
            },
          );
        },
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) {
          return SettingsScreen(
            onBack: () => Navigator.of(routeContext).pop(),
            onOpenCategories: () {
              Navigator.of(routeContext).push(
                MaterialPageRoute<void>(
                  builder: (catContext) {
                    return CategoriesScreen(
                      onBack: () => Navigator.of(catContext).pop(),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onOpenSettings: _openSettings,
        onSeeAllTransactions: () => setState(() => _tabIndex = 1),
        onSelectTransaction: _openTransactionDetails,
      ),
      TransactionsScreen(
        onSelectTransaction: _openTransactionDetails,
        onAddTransaction: () => _openAddTransaction(),
      ),
      const BudgetsScreen(),
      const InsightsScreen(),
    ];

    return AppBottomShell(
      currentIndex: _tabIndex,
      onSelectTab: (index) => setState(() => _tabIndex = index),
      onAddPressed: () => _openAddTransaction(),
      child: IndexedStack(
        index: _tabIndex,
        children: pages,
      ),
    );
  }
}
