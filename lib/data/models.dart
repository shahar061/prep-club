import 'package:flutter/widgets.dart';

enum RecipeSource { reel, tiktok, manual }

enum Difficulty { easy, medium, hard }

/// Supermarket sections, in the order we walk the store.
enum Aisle { veg, meat, dairy, bakery, pantry, frozen, other }

class Ingredient {
  const Ingredient({required this.name, this.quantity, this.unit = '', this.aisle = Aisle.other, this.guessed = false});

  final String name;

  /// Amount for the recipe's base [Recipe.portions]. Null for "to taste".
  final double? quantity;
  final String unit;
  final Aisle aisle;

  /// True when the AI had to guess the amount (it was not said in the video).
  final bool guessed;

  Ingredient copyWith({double? quantity, bool? guessed}) =>
      Ingredient(name: name, quantity: quantity ?? this.quantity, unit: unit, aisle: aisle, guessed: guessed ?? this.guessed);
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.source,
    required this.minutes,
    required this.portions,
    required this.ingredients,
    required this.steps,
    required this.color,
    this.sourceUrl,
    this.difficulty = Difficulty.easy,
    this.vegetarian = false,
    this.freezes = false,
    this.timesCooked = 0,
    this.loved = false,
    this.isNew = false,
    this.mainTag,
  });

  final String id;
  final String title;
  final RecipeSource source;
  final String? sourceUrl;
  final int minutes;

  /// Portions the ingredient amounts are written for.
  final int portions;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final Color color;
  final Difficulty difficulty;
  final bool vegetarian;
  final bool freezes;
  final int timesCooked;
  final bool loved;
  final bool isNew;

  /// A short highlight such as "Chicken" shown as a pill.
  final String? mainTag;

  bool get tried => timesCooked > 0;

  Recipe copyWith({String? id, int? timesCooked, bool? loved, bool? isNew, List<Ingredient>? ingredients}) => Recipe(
    id: id ?? this.id,
    title: title,
    source: source,
    sourceUrl: sourceUrl,
    minutes: minutes,
    portions: portions,
    ingredients: ingredients ?? this.ingredients,
    steps: steps,
    color: color,
    difficulty: difficulty,
    vegetarian: vegetarian,
    freezes: freezes,
    timesCooked: timesCooked ?? this.timesCooked,
    loved: loved ?? this.loved,
    isNew: isNew ?? this.isNew,
    mainTag: mainTag,
  );
}

/// One dish on next week's menu.
class MenuEntry {
  const MenuEntry({required this.recipeId, required this.portions});

  final String recipeId;
  final int portions;

  MenuEntry copyWith({int? portions}) => MenuEntry(recipeId: recipeId, portions: portions ?? this.portions);
}

/// One merged line on the shopping list.
class ShoppingItem {
  const ShoppingItem({
    required this.key,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.aisle,
    required this.fromRecipes,
  });

  /// Stable id used to remember the checked state.
  final String key;
  final String name;
  final double? quantity;
  final String unit;
  final Aisle aisle;
  final int fromRecipes;
}
