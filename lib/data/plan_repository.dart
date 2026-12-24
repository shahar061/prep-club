import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/kitchen/kitchen_controller.dart';
import 'models.dart';
import 'recipes_repository.dart';
import 'sample_data.dart';

/// Next week's menu.
class MenuNotifier extends Notifier<List<MenuEntry>> {
  @override
  List<MenuEntry> build() => List.of(sampleMenu);

  bool contains(String recipeId) => state.any((e) => e.recipeId == recipeId);

  void add(String recipeId, int portions) {
    if (contains(recipeId)) return;
    state = [...state, MenuEntry(recipeId: recipeId, portions: portions)];
  }

  void remove(String recipeId) => state = state.where((e) => e.recipeId != recipeId).toList();

  void setPortions(String recipeId, int portions) =>
      state = [for (final e in state) e.recipeId == recipeId ? e.copyWith(portions: portions.clamp(1, 20)) : e];
}

final menuProvider = NotifierProvider<MenuNotifier, List<MenuEntry>>(MenuNotifier.new);

/// The menu without dishes that are no longer in the pool. A removed dish
/// stays in [menuProvider], so undoing the removal brings it back here.
final currentMenuProvider = Provider<List<MenuEntry>>((ref) {
  final ids = {for (final r in ref.watch(recipesProvider)) r.id};
  return ref.watch(menuProvider).where((e) => ids.contains(e.recipeId)).toList();
});

class SwipeState {
  const SwipeState({this.seen = const {}, this.lastMatchId});

  /// Recipes swiped this round. Ids rather than a position, because the deck
  /// changes under us when the partner adds or removes a recipe.
  final Set<String> seen;

  /// Set when the last "yes" matched the partner. Cleared by the UI.
  final String? lastMatchId;
}

/// Swipe-to-plan. Phase 1 simulates the partner's answers with
/// [samplePartnerYes]; Phase 5 reads them from Supabase.
class SwipeNotifier extends Notifier<SwipeState> {
  @override
  SwipeState build() => const SwipeState();

  /// Recipes still to swipe: not on the menu and not swiped this round.
  List<Recipe> deck() {
    final menu = ref.read(menuProvider);
    return ref.read(recipesProvider).where((r) => !state.seen.contains(r.id) && !menu.any((m) => m.recipeId == r.id)).toList();
  }

  bool partnerSaidYes(String recipeId) => samplePartnerYes.contains(recipeId);

  void no(Recipe recipe) => state = SwipeState(seen: {...state.seen, recipe.id});

  /// Returns true when it is a match.
  bool yes(Recipe recipe) {
    final match = partnerSaidYes(recipe.id);
    if (match) {
      ref.read(menuProvider.notifier).add(recipe.id, recipe.portions);
      ref.read(kitchenProvider.notifier).addXp(XpReward.match);
    }
    state = SwipeState(seen: {...state.seen, recipe.id}, lastMatchId: match ? recipe.id : null);
    return match;
  }

  void clearMatch() => state = SwipeState(seen: state.seen);

  void restart() => state = const SwipeState();
}

final swipeProvider = NotifierProvider<SwipeNotifier, SwipeState>(SwipeNotifier.new);
