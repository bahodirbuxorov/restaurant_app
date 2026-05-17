import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:retaurant/app.dart';
import 'package:retaurant/data/menu_repository.dart';
import 'package:retaurant/data/staff_repository.dart';
import 'package:retaurant/data/table_repository.dart';
import 'package:retaurant/presentation/providers/billing_provider.dart';
import 'package:retaurant/presentation/providers/kitchen_provider.dart';
import 'package:retaurant/presentation/providers/restaurant_provider.dart';
import 'package:retaurant/presentation/providers/session_provider.dart';
import 'package:retaurant/presentation/screens/billing_screen.dart';
import 'package:retaurant/presentation/screens/kitchen_queue_screen.dart';
import 'package:retaurant/presentation/screens/order_history_screen.dart';
import 'package:retaurant/presentation/screens/reports_screen.dart';

Widget _bootApp() {
  final menuRepo = MenuRepository();
  final tableRepo = TableRepository();
  final staffRepo = StaffRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SessionProvider(staffRepo)),
      ChangeNotifierProvider(
        create: (_) => RestaurantProvider(
          menuRepo: menuRepo,
          tableRepo: tableRepo,
        ),
      ),
      ChangeNotifierProvider(create: (_) => KitchenProvider()),
      ChangeNotifierProxyProvider<RestaurantProvider, BillingProvider>(
        create: (context) => BillingProvider(
          restaurant: context.read<RestaurantProvider>(),
        ),
        update: (_, restaurant, previous) =>
            previous ?? BillingProvider(restaurant: restaurant),
      ),
    ],
    child: const BitePlateApp(),
  );
}

/// Mounts a single screen with the same providers the dashboard sees. Used
/// to test individual screens at constrained sizes without needing the
/// scrollable TabBar.
Widget _mountScreen(Widget screen) {
  final menuRepo = MenuRepository();
  final tableRepo = TableRepository();
  final staffRepo = StaffRepository();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => SessionProvider(staffRepo)),
      ChangeNotifierProvider(
        create: (_) => RestaurantProvider(
          menuRepo: menuRepo,
          tableRepo: tableRepo,
        ),
      ),
      ChangeNotifierProvider(create: (_) => KitchenProvider()),
      ChangeNotifierProxyProvider<RestaurantProvider, BillingProvider>(
        create: (context) => BillingProvider(
          restaurant: context.read<RestaurantProvider>(),
        ),
        update: (_, restaurant, previous) =>
            previous ?? BillingProvider(restaurant: restaurant),
      ),
    ],
    child: MaterialApp(home: Scaffold(body: screen)),
  );
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  await tester.binding.setSurfaceSize(size);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.binding.setSurfaceSize(null);
  });
}

/// Scrolls a scrollable TabBar until [tabLabel] becomes hit-testable, then
/// taps it. No-op (just taps) if it's already visible.
Future<void> _tapTab(WidgetTester tester, String tabLabel) async {
  final tabBar = find.byType(TabBar);
  final target = find.descendant(of: tabBar, matching: find.text(tabLabel));
  if (target.evaluate().isNotEmpty) {
    try {
      await tester.dragUntilVisible(
        target,
        tabBar,
        const Offset(-80, 0),
      );
    } catch (_) {
      // Already visible — dragUntilVisible throws if it can't find offscreen.
    }
  }
  await tester.tap(target.last);
  await tester.pumpAndSettle();
}

void main() {
  group('Role login', () {
    testWidgets('renders branding + role cards on launch', (tester) async {
      await tester.pumpWidget(_bootApp());
      expect(find.text('BitePlate'), findsOneWidget);
      expect(find.text('Choose your role'), findsOneWidget);
      for (final label in ['Manager', 'Waiter', 'Head Chef', 'Cashier']) {
        expect(find.text(label), findsOneWidget,
            reason: 'role card "$label" must be visible');
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('Dashboard layout', () {
    for (final entry in {
      'narrow phone (360x780)': const Size(360, 780),
      'wide tablet (1280x800)': const Size(1280, 800),
    }.entries) {
      testWidgets('Manager dashboard walks every tab at ${entry.key}',
          (tester) async {
        await _setSize(tester, entry.value);
        await tester.pumpWidget(_bootApp());
        await tester.tap(find.text('Manager'));
        await tester.pumpAndSettle();

        expect(find.text('BitePlate'), findsOneWidget);
        expect(find.textContaining('Manager'), findsWidgets);

        for (final tab in const [
          'Tables',
          'Kitchen',
          'Billing',
          'History',
          'Reports',
        ]) {
          await _tapTab(tester, tab);
          final ex = tester.takeException();
          expect(ex, isNull,
              reason:
                  'Tab "$tab" at ${entry.key} threw:\n${ex?.toString()}');
        }
      });
    }

    testWidgets('Waiter sees only Tables tab', (tester) async {
      await _setSize(tester, const Size(900, 800));
      await tester.pumpWidget(_bootApp());
      await tester.tap(find.text('Waiter'));
      await tester.pumpAndSettle();

      expect(find.text('Tables'), findsWidgets);
      expect(find.text('Kitchen'), findsNothing);
      expect(find.text('Billing'), findsNothing);
      expect(find.text('Reports'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Sign-out returns to role picker without crash',
        (tester) async {
      await _setSize(tester, const Size(900, 800));
      await tester.pumpWidget(_bootApp());
      await tester.tap(find.text('Manager'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Sign out'));
      await tester.pumpAndSettle();

      expect(find.text('Choose your role'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Individual screens at narrow phone (360x780)', () {
    // These are the screens most likely to overflow because they pack a lot
    // of information; mount them directly so we don't have to fight the
    // scrollable TabBar.
    const narrow = Size(360, 780);

    testWidgets('KitchenQueueScreen lays out without overflow',
        (tester) async {
      await _setSize(tester, narrow);
      await tester.pumpWidget(_mountScreen(const KitchenQueueScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Kitchen queue'), findsOneWidget);
      expect(find.text('Queue is empty.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('BillingScreen empty-state lays out without overflow',
        (tester) async {
      await _setSize(tester, narrow);
      await tester.pumpWidget(_mountScreen(const BillingScreen()));
      await tester.pumpAndSettle();
      expect(find.text('No orders awaiting billing.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('OrderHistoryScreen empty-state lays out without overflow',
        (tester) async {
      await _setSize(tester, narrow);
      await tester.pumpWidget(_mountScreen(const OrderHistoryScreen()));
      await tester.pumpAndSettle();
      expect(find.text('No orders logged yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ReportsScreen lays out without overflow', (tester) async {
      await _setSize(tester, narrow);
      await tester.pumpWidget(_mountScreen(const ReportsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Last 30 days'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Tables flow', () {
    testWidgets('Seat a customer at Table 1', (tester) async {
      await _setSize(tester, const Size(900, 900));
      await tester.pumpWidget(_bootApp());
      await tester.tap(find.text('Waiter'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Free • '), findsOneWidget);

      await tester.tap(find.text('T1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seat customer'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Smith party');
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Occupied'), findsWidgets);
      expect(find.textContaining('Smith party'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Seated table card does not overflow at narrow phone',
        (tester) async {
      await _setSize(tester, const Size(360, 780));
      await tester.pumpWidget(_bootApp());
      await tester.tap(find.text('Waiter'));
      await tester.pumpAndSettle();

      // Seat a guest with a deliberately long party name to stress-test
      // the card layout.
      await tester.tap(find.text('T1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seat customer'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byType(TextField), 'The Llewellyn-Smith party of four');
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      // No render overflow from the now-Occupied card.
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Occupied'), findsWidgets);
    });
  });
}
