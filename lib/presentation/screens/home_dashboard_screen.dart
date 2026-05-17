import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../providers/session_provider.dart';
import '../widgets/role_badge.dart';
import 'billing_screen.dart';
import 'kitchen_queue_screen.dart';
import 'order_history_screen.dart';
import 'reports_screen.dart';
import 'tables_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.current;

    // Defensive: when sign-out fires, this widget may briefly rebuild
    // before the Consumer in app.dart swaps it out. Show an empty frame
    // instead of dereferencing a null user.
    if (user == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final role = user.role;

    final tabs = <_DashTab>[
      if (role.canManageTables)
        _DashTab(AppStrings.tables, Icons.table_restaurant_outlined,
            const TablesScreen()),
      if (role.canWorkKitchen)
        _DashTab(AppStrings.kitchen, Icons.local_fire_department_outlined,
            const KitchenQueueScreen()),
      if (role.canBill)
        _DashTab(AppStrings.billing, Icons.receipt_long_outlined,
            const BillingScreen()),
      if (role.canViewHistory)
        _DashTab(AppStrings.history, Icons.history,
            const OrderHistoryScreen()),
      if (role.canViewReports)
        _DashTab(AppStrings.reports, Icons.insights_outlined,
            const ReportsScreen()),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 12,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.restaurant, size: 22),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppStrings.appName,
                  style: TextStyle(fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(child: RoleBadge(role: role, name: user.name)),
            ),
            IconButton(
              tooltip: 'Sign out',
              icon: const Icon(Icons.logout),
              onPressed: () => context.read<SessionProvider>().signOut(),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabs: tabs
                .map((t) => Tab(icon: Icon(t.icon), text: t.label))
                .toList(),
          ),
        ),
        body: TabBarView(children: tabs.map((t) => t.screen).toList()),
      ),
    );
  }
}

class _DashTab {
  const _DashTab(this.label, this.icon, this.screen);
  final String label;
  final IconData icon;
  final Widget screen;
}
