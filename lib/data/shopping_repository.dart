import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'plan_repository.dart';
import 'recipes_repository.dart';

/// Merges the ingredients of every dish on the menu into one list: amounts
/// are scaled to the menu's portions, and the same item in the same unit is
/// added up. Sorted by aisle so the list follows a walk through the store.
List<ShoppingItem> buildShoppingList(List<MenuEntry> menu, List<Recipe> recipes) {
  final byId = {for (final r in recipes) r.id: r};
  final merged = <String, ({String name, double? qty, String unit, Aisle aisle, int count})>{};

  for (final entry in menu) {
    final recipe = byId[entry.recipeId];
    if (recipe == null) continue;
    final factor = entry.portions / recipe.portions;
    for (final ing in recipe.ingredients) {
      final key = '${ing.name.trim().toLowerCase()}|${ing.unit.trim().toLowerCase()}';
      final scaled = ing.quantity == null ? null : ing.quantity! * factor;
      final prev = merged[key];
      if (prev == null) {
        merged[key] = (name: ing.name, qty: scaled, unit: ing.unit, aisle: ing.aisle, count: 1);
      } else {
        final qty = (prev.qty == null && scaled == null) ? null : (prev.qty ?? 0) + (scaled ?? 0);
        merged[key] = (name: prev.name, qty: qty, unit: prev.unit, aisle: prev.aisle, count: prev.count + 1);
      }
    }
  }

  final items = [
    for (final e in merged.entries)
      ShoppingItem(
        key: e.key,
        name: e.value.name,
        quantity: e.value.qty,
        unit: e.value.unit,
        aisle: e.value.aisle,
        fromRecipes: e.value.count,
      ),
  ];
  items.sort((a, b) {
    final byAisle = a.aisle.index.compareTo(b.aisle.index);
    return byAisle != 0 ? byAisle : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return items;
}

/// Rounds amounts to something you can actually buy or measure.
String formatQuantity(double? q, String unit) {
  if (q == null) return unit;
  double r;
  if (q >= 100) {
    r = (q / 10).round() * 10;
  } else if (q >= 10) {
    r = q.roundToDouble();
  } else {
    r = (q * 2).round() / 2; // halves are fine for spoons and pieces
    if (r == 0) r = 0.5;
  }
  final text = r == r.roundToDouble() ? r.toInt().toString() : r.toStringAsFixed(1);
  return unit.isEmpty ? text : '$text $unit';
}

final shoppingListProvider = Provider<List<ShoppingItem>>(
  (ref) => buildShoppingList(ref.watch(currentMenuProvider), ref.watch(recipesProvider)),
);

/// Which items are in the cart (by [ShoppingItem.key]).
class CheckedItemsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggle(String key) => state = state.contains(key) ? ({...state}..remove(key)) : {...state, key};

  void clear() => state = {};
}

final checkedItemsProvider = NotifierProvider<CheckedItemsNotifier, Set<String>>(CheckedItemsNotifier.new);
