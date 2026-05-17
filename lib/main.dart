import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/menu_repository.dart';
import 'data/staff_repository.dart';
import 'data/table_repository.dart';
import 'presentation/providers/billing_provider.dart';
import 'presentation/providers/kitchen_provider.dart';
import 'presentation/providers/restaurant_provider.dart';
import 'presentation/providers/session_provider.dart';

void main() {
  // In-memory repositories — single instance per app launch.
  final menuRepo = MenuRepository();
  final tableRepo = TableRepository();
  final staffRepo = StaffRepository();

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SessionProvider(staffRepo)),
      ChangeNotifierProvider(
        create: (_) => RestaurantProvider(
          menuRepo: menuRepo,
          tableRepo: tableRepo,
        ),
      ),
      ChangeNotifierProvider(create: (_) => KitchenProvider()),
      // Billing depends on Restaurant: use a ProxyProvider-style setup.
      ChangeNotifierProxyProvider<RestaurantProvider, BillingProvider>(
        create: (context) => BillingProvider(
          restaurant: context.read<RestaurantProvider>(),
        ),
        update: (_, restaurant, previous) =>
            previous ?? BillingProvider(restaurant: restaurant),
      ),
    ],
    child: const BitePlateApp(),
  ));
}
