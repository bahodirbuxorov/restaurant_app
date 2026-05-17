# BitePlate — Smart Restaurant Management System

A Flutter prototype for **Unit 27 (Y/615/1651) — Advanced Programming**, Task 3.
Built around the brief in `assets/Unit27_BitePlate_Assignment_Brief.docx`.

## Language & IDE justification

I chose **Dart 3 / Flutter 3** in **Android Studio**.

Dart is a fully object-oriented language: every value is an object, every class is reference-typed, and the type system supports `abstract` classes, interfaces (every class is implicitly one), generics, mixins, named/factory constructors and sealed hierarchies. That makes it a first-class home for the OOP and design-pattern work the brief is grading — the same patterns documented in *Design Patterns* (Gamma et al., 1994) translate to Dart with no compromise. Flutter gives me a single, hot-reloadable runtime for a touch-style restaurant UI without the brief's "console-only" floor. Android Studio is the official IDE and ships the Dart Analyzer + integrated debugger, which I used throughout to enforce lint cleanliness (`flutter_lints` ruleset, see `analysis_options.yaml`).

## Run instructions

```bash
flutter pub get
flutter run -d windows          # or -d chrome, -d macos, -d emulator-5554
```

The app has no external network or persistence dependencies — first launch lands on the **Role picker**.

## Project layout (Clean Architecture)

```
lib/
├── core/                         # framework-agnostic helpers (no Flutter imports)
│   ├── constants/                # strings, dimensions
│   ├── theme/                    # Material 3 theme
│   ├── utils/                    # currency + date formatters, id generator
│   └── errors/                   # typed RestaurantException hierarchy
├── domain/                       # pure Dart — entities, enums, patterns
│   ├── enums/                    # StaffRole, OrderStatus, TableStatus
│   ├── entities/                 # MenuItem hierarchy, ComboMeal, Order, OrderItem,
│   │                              # RestaurantTable, Bill, BillLineItem, Staff
│   └── patterns/
│       ├── command/              # COMMAND  — KitchenCommand + Prepare/Cancel/Expedite + KitchenQueue
│       ├── strategy/             # STRATEGY — PricingStrategy + Standard/HappyHour/Loyalty/Group
│       ├── observer/             # OBSERVER — OrderObserver + Waiter/Manager/Kitchen notifiers
│       ├── state/                # STATE    — TableState + Free/Reserved/Occupied/AwaitingBill/Cleared
│       └── decorator/            # DECORATOR — MenuItemDecorator + ExtraTopping/AllergenFlag/Substitution
├── data/                         # in-memory repositories + the SINGLETON log
│   ├── order_history_log.dart    # SINGLETON + ITERATOR
│   ├── menu_repository.dart
│   ├── table_repository.dart
│   └── staff_repository.dart
└── presentation/
    ├── providers/                # one ChangeNotifier per concern
    ├── screens/                  # role login, dashboard, tables, order builder,
    │                              # kitchen queue, billing, history, reports
    └── widgets/                  # reusable Cards, tiles, badges
```

## Design pattern map

| # | Pattern    | Category    | Where it lives                                                |
| - | ---------- | ----------- | ------------------------------------------------------------- |
| 1 | Command    | Behavioural | `lib/domain/patterns/command/` (KitchenQueue invoker + 3 cmds)|
| 2 | Singleton  | Creational  | `lib/data/order_history_log.dart` (`OrderHistoryLog.instance`)|
| 3 | Strategy   | Behavioural | `lib/domain/patterns/strategy/` (4 pricing strategies)        |
| 4 | Observer   | Behavioural | `lib/domain/patterns/observer/` (3 notifiers + Order subject) |
| 5 | State      | Behavioural | `lib/domain/patterns/state/` (5 table states)                 |
| 6 | Composite  | Structural  | `lib/domain/entities/combo_meal.dart`                         |
| 7 | Decorator  | Structural  | `lib/domain/patterns/decorator/` (3 decorators)               |

`OrderHistoryLog` also satisfies the brief's **Iterator** requirement via `IterableMixin` (`for (final r in OrderHistoryLog.instance)`).

## End-to-end demo flow (also the test plan)

1. **Role picker** → choose *Waiter*.
2. **Tables** tab → tap a free table → *Seat customer* → enter a party name.
   State transitions are visible on the tile (Free → Occupied).
3. *Build / view order* → add a Starter, then a Main with *extra cheese* + *flag: contains nuts*
   (Decorator), then a Combo (Composite — single price for the whole bundle).
4. *Send to kitchen* — a `PrepareOrderCommand` is pushed onto the queue.
5. Sign out → continue as *Head Chef* → **Kitchen** tab. See the pending command and the
   live observer feed (Waiter + Manager + Kitchen channels). Press **Undo last action**.
6. Sign out → continue as *Cashier* → **Billing** tab. Pick the order, switch the pricing
   strategy dropdown to *Happy Hour* / *Loyalty* / *Group* — the bill total updates instantly.
   Optionally enter a tip % and split between guests. **Settle bill**.
7. Sign out → continue as *Manager* → **Reports** tab. The just-settled order shows in
   *Top items*, *Revenue by category*, and the rolling 30-day totals — all served by the
   `OrderHistoryLog` Singleton iterator.

## Screenshots required by the brief

Capture at least four of the following:
1. Role picker
2. Tables grid showing mixed states
3. Order builder with Decorator switches and Composite combo
4. Kitchen queue with live observer feed + Undo
5. Billing screen with Strategy dropdown open
6. Reports dashboard

## Secure coding notes

* All user input flows through providers, which raise typed `RestaurantException`s
  on bad input (`InvalidOrderException`, `InvalidTableTransitionException`, etc.).
* Screens catch those exceptions and surface a `SnackBar` — no raw stack traces.
* No hardcoded secrets, no network calls, no file system writes.
* Illegal state transitions are blocked at the domain layer (the `TableState`
  base throws `StateError` for any action not explicitly opted-in by the
  current concrete state).

## See also

* `EVALUATION.md` — 300–400 word technical evaluation (Task 3c, Distinction criterion).
* `assets/Unit27_BitePlate_Assignment_Brief.docx` — original brief.
