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

class SwipeState {
  const SwipeState({this.index = 0, this.lastMatchId, this.mySwipes = 0});

  final int index;

  /// Set when the last "yes" matched the partner. Cleared by the UI.
  final String? lastMatchId;
  final int mySwipes;
}

/// Swipe-to-plan. Phase 1 simulates the partner's answers with
/// [samplePartnerYes]; Phase 5 reads them from Supabase.
class SwipeNotifier extends Notifier<SwipeState> {
  @override
  SwipeState build() => const SwipeState();

  /// Recipes still to swipe: everything not already on the menu.
  List<Recipe> deck() {
    final menu = ref.read(menuProvider);
    return ref.read(recipesProvider).where((r) => !menu.any((m) => m.recipeId == r.id)).toList();
  }

  bool partnerSaidYes(String recipeId) => samplePartnerYes.contains(recipeId);

  void no() => state = SwipeState(index: state.index + 1, mySwipes: state.mySwipes + 1);

  /// Returns true when it is a match.
  bool yes(Recipe recipe) {
    if (partnerSaidYes(recipe.id)) {
      ref.read(menuProvider.notifier).add(recipe.id, recipe.portions);
      ref.read(kitchenProvider.notifier).addXp(XpReward.match);
      // The matched card leaves the deck, so the index stays put.
      state = SwipeState(index: state.index, lastMatchId: recipe.id, mySwipes: state.mySwipes + 1);
      return true;
    }
    state = SwipeState(index: state.index + 1, mySwipes: state.mySwipes + 1);
    return false;
  }

  void clearMatch() => state = SwipeState(index: state.index, mySwipes: state.mySwipes);

  void restart() => state = const SwipeState();
}

final swipeProvider = NotifierProvider<SwipeNotifier, SwipeState>(SwipeNotifier.new);
