import '../domain/entities/combo_meal.dart';
import '../domain/entities/menu_item.dart';

/// In-memory menu seed. Acts as a tiny Factory: clients ask for the
/// catalogue and never `new` a MenuItem subclass directly.
class MenuRepository {
  MenuRepository();

  final List<MenuItem> _starters = [
    Starter(id: 'S-01', name: 'Garlic Bread', basePrice: 4.50),
    Starter(id: 'S-02', name: 'Caesar Salad', basePrice: 6.75, allergens: ['Egg']),
    Starter(id: 'S-03', name: 'Tomato Soup', basePrice: 5.25),
  ];

  final List<MenuItem> _mains = [
    MainCourse(id: 'M-01', name: 'Classic Burger', basePrice: 11.50, allergens: ['Gluten']),
    MainCourse(id: 'M-02', name: 'Margherita Pizza', basePrice: 10.00, allergens: ['Gluten', 'Dairy']),
    MainCourse(id: 'M-03', name: 'Grilled Salmon', basePrice: 14.95, allergens: ['Fish']),
    MainCourse(id: 'M-04', name: 'Veggie Wrap', basePrice: 9.25),
  ];

  final List<MenuItem> _desserts = [
    Dessert(id: 'D-01', name: 'Cheesecake', basePrice: 5.50, allergens: ['Dairy', 'Gluten']),
    Dessert(id: 'D-02', name: 'Fruit Salad', basePrice: 4.25),
  ];

  final List<MenuItem> _beverages = [
    Beverage(id: 'B-01', name: 'Sparkling Water', basePrice: 2.00),
    Beverage(id: 'B-02', name: 'House Lemonade', basePrice: 2.95),
    Beverage(id: 'B-03', name: 'Espresso', basePrice: 2.50),
  ];

  late final List<MenuItem> _combos = [
    ComboMeal(
      id: 'C-01',
      name: 'Burger Meal',
      children: [_mains[0], _starters[0], _beverages[1]],
      discount: 2.50,
    ),
    ComboMeal(
      id: 'C-02',
      name: 'Lunch Lite',
      children: [_starters[2], _desserts[1], _beverages[0]],
      discount: 1.50,
    ),
  ];

  List<MenuItem> get starters => List.unmodifiable(_starters);
  List<MenuItem> get mains => List.unmodifiable(_mains);
  List<MenuItem> get desserts => List.unmodifiable(_desserts);
  List<MenuItem> get beverages => List.unmodifiable(_beverages);
  List<MenuItem> get combos => List.unmodifiable(_combos);

  List<MenuItem> get all => [
        ..._starters,
        ..._mains,
        ..._desserts,
        ..._beverages,
        ..._combos,
      ];
}
