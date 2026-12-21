import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models.dart';
import 'sample_data.dart';

/// The shared recipe pool. In-memory for Phase 1; Phase 3 swaps the body of
/// this notifier for Supabase queries + realtime without touching the UI.
class RecipesNotifier extends Notifier<List<Recipe>> {
  @override
  List<Recipe> build() => List.of(sampleRecipes);

  Recipe? byId(String id) {
    for (final r in state) {
      if (r.id == id) return r;
    }
    return null;
  }

  void add(Recipe recipe) => state = [recipe, ...state];

  void update(Recipe recipe) => state = [for (final r in state) r.id == recipe.id ? recipe : r];

  void markCooked(String id) {
    final r = byId(id);
    if (r != null) update(r.copyWith(timesCooked: r.timesCooked + 1, isNew: false));
  }
}

final recipesProvider = NotifierProvider<RecipesNotifier, List<Recipe>>(RecipesNotifier.new);

final recipeByIdProvider = Provider.family<Recipe?, String>((ref, id) {
  final all = ref.watch(recipesProvider);
  for (final r in all) {
    if (r.id == id) return r;
  }
  return null;
});

enum PoolFilter { all, notTried, quick, veggie }

class PoolQuery {
  const PoolQuery({this.text = '', this.filter = PoolFilter.all});

  final String text;
  final PoolFilter filter;
}

class PoolQueryNotifier extends Notifier<PoolQuery> {
  @override
  PoolQuery build() => const PoolQuery();

  void setText(String text) => state = PoolQuery(text: text, filter: state.filter);
  void setFilter(PoolFilter filter) => state = PoolQuery(text: state.text, filter: filter);
}

final poolQueryProvider = NotifierProvider<PoolQueryNotifier, PoolQuery>(PoolQueryNotifier.new);

/// Pure filter, kept separate so it is easy to unit test.
List<Recipe> filterRecipes(List<Recipe> recipes, PoolQuery q) {
  final text = q.text.trim().toLowerCase();
  return recipes.where((r) {
    if (text.isNotEmpty &&
        !r.title.toLowerCase().contains(text) &&
        !r.ingredients.any((i) => i.name.toLowerCase().contains(text))) {
      return false;
    }
    return switch (q.filter) {
      PoolFilter.all => true,
      PoolFilter.notTried => !r.tried,
      PoolFilter.quick => r.minutes <= 30,
      PoolFilter.veggie => r.vegetarian,
    };
  }).toList();
}

final filteredRecipesProvider = Provider<List<Recipe>>(
  (ref) => filterRecipes(ref.watch(recipesProvider), ref.watch(poolQueryProvider)),
);
