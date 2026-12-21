import 'package:flutter/widgets.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:prep_club/data/models.dart';
import 'package:prep_club/data/sample_data.dart';
import 'package:prep_club/data/shopping_repository.dart';

void main() {
  group('buildShoppingList', () {
    test('merges the same ingredient across dishes and counts them', () {
      final items = buildShoppingList(const [
        MenuEntry(recipeId: 'gochujang-chicken', portions: 4),
        MenuEntry(recipeId: 'green-shakshuka', portions: 4),
      ], sampleRecipes);
      final garlic = items.singleWhere((i) => i.name == 'Garlic cloves');
      expect(garlic.quantity, 6); // 4 + 2
      expect(garlic.fromRecipes, 2);
    });

    test('scales amounts to the portions on the menu', () {
      final items = buildShoppingList(const [MenuEntry(recipeId: 'gochujang-chicken', portions: 8)], sampleRecipes);
      expect(items.singleWhere((i) => i.name == 'Chicken thighs').quantity, 1600);
    });

    test('keeps different units apart', () {
      final recipes = [
        Recipe(
          id: 'a',
          title: 'A',
          source: RecipeSource.manual,
          minutes: 1,
          portions: 1,
          steps: const [],
          color: const Color(0xFF000000),
          ingredients: const [Ingredient(name: 'Milk', quantity: 1, unit: 'l')],
        ),
        Recipe(
          id: 'b',
          title: 'B',
          source: RecipeSource.manual,
          minutes: 1,
          portions: 1,
          steps: const [],
          color: const Color(0xFF000000),
          ingredients: const [Ingredient(name: 'milk', quantity: 200, unit: 'ml')],
        ),
      ];
      final items = buildShoppingList(const [
        MenuEntry(recipeId: 'a', portions: 1),
        MenuEntry(recipeId: 'b', portions: 1),
      ], recipes);
      expect(items, hasLength(2));
    });

    test('is sorted by aisle', () {
      final items = buildShoppingList(sampleMenu, sampleRecipes);
      final aisles = items.map((i) => i.aisle.index).toList();
      expect(aisles, [...aisles]..sort());
    });

    test('skips dishes that are no longer in the pool', () {
      expect(buildShoppingList(const [MenuEntry(recipeId: 'gone', portions: 2)], sampleRecipes), isEmpty);
    });
  });

  group('formatQuantity', () {
    test('rounds to sensible amounts', () {
      expect(formatQuantity(1600, 'g'), '1600 g');
      expect(formatQuantity(1234, 'g'), '1230 g');
      expect(formatQuantity(13.4, 'g'), '13 g');
      expect(formatQuantity(1.3, 'tbsp'), '1.5 tbsp');
      expect(formatQuantity(3, ''), '3');
      expect(formatQuantity(0.1, 'tsp'), '0.5 tsp');
      expect(formatQuantity(null, 'to taste'), 'to taste');
    });
  });
}
