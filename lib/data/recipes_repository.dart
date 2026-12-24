import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/household/household_controller.dart';
import 'backend.dart';
import 'models.dart';
import 'pool_repository.dart';

export 'pool_repository.dart' show PoolFailure, PoolFailureKind;

/// One kitchen's recipe pool, kept in step with the server: when either
/// partner changes something, both phones re-read the pool.
class PoolController extends AsyncNotifier<List<Recipe>> {
  PoolController(this.kitchenId);

  final String kitchenId;

  PoolRepository get _repo => ref.read(poolRepositoryProvider);

  bool _fetching = false;
  bool _fetchAgain = false;

  @override
  Future<List<Recipe>> build() async {
    final repo = ref.watch(poolRepositoryProvider);
    // Listen first, so nothing slips in between the first read and going live.
    final changes = repo.changes(kitchenId).listen((_) => refresh());
    ref.onDispose(changes.cancel);
    _fetching = true;
    try {
      return await repo.fetch(kitchenId);
    } finally {
      _fetching = false;
      // After this build's own result has landed.
      if (_fetchAgain) Timer.run(refresh);
    }
  }

  /// Re-reads the pool without going through a loading state. A call during a
  /// read makes that read run once more, so the last change always wins.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    if (_fetching) {
      _fetchAgain = true;
      return;
    }
    _fetching = true;
    try {
      do {
        _fetchAgain = false;
        final recipes = await _repo.fetch(kitchenId);
        if (!ref.mounted) return;
        if (!_fetchAgain) state = AsyncData(recipes);
      } while (_fetchAgain);
    } on PoolFailure {
      // Keep what we have; the next change or reconnect tries again.
    } finally {
      _fetching = false;
    }
  }

  /// Saves recipes to the pool and returns them as stored.
  Future<List<Recipe>> add(List<Recipe> recipes) async {
    final added = await _repo.add(kitchenId, recipes);
    if (ref.mounted) {
      final ids = {for (final r in added) r.id};
      state = AsyncData([...added, ..._current.where((r) => !ids.contains(r.id))]);
      unawaited(refresh());
    }
    return added;
  }

  Future<void> setLoved(String id, bool loved) =>
      _optimistic((all) => [for (final r in all) r.id == id ? r.copyWith(loved: loved) : r], () => _repo.setLoved(id, loved));

  Future<void> markCooked(String id) => _optimistic(
    (all) => [for (final r in all) r.id == id ? r.copyWith(timesCooked: r.timesCooked + 1, isNew: false) : r],
    () => _repo.markCooked(id),
  );

  Future<void> remove(String id) => _optimistic((all) => all.where((r) => r.id != id).toList(), () => _repo.setRemoved(id, true));

  /// Undoes [remove].
  Future<void> restore(String id) => _optimistic((all) => all, () => _repo.setRemoved(id, false));

  List<Recipe> get _current => state.value ?? const [];

  /// Shows the change right away, saves it, then settles on what the server
  /// has. If saving fails, puts the old pool back and rethrows.
  Future<void> _optimistic(List<Recipe> Function(List<Recipe>) change, Future<void> Function() save) async {
    final before = _current;
    final after = change(before);
    state = AsyncData(after);
    try {
      await save();
    } on PoolFailure {
      // Unless a newer read already replaced our version.
      if (ref.mounted && identical(state.value, after)) state = AsyncData(before);
      rethrow;
    }
    if (ref.mounted) unawaited(refresh());
  }
}

/// Pools by kitchen id, so switching kitchens never shows the old one's recipes.
final kitchenPoolProvider = AsyncNotifierProvider.autoDispose.family<PoolController, List<Recipe>, String>(PoolController.new);

final _kitchenIdProvider = Provider<String?>((ref) => ref.watch(householdProvider.select((h) => h.value?.id)));

/// Our kitchen's pool with its loading and error states.
final poolProvider = Provider<AsyncValue<List<Recipe>>>((ref) {
  final id = ref.watch(_kitchenIdProvider);
  return id == null ? const AsyncData([]) : ref.watch(kitchenPoolProvider(id));
});

/// Changes to our kitchen's pool. Only use it inside the app, where there is a
/// kitchen.
final poolControllerProvider = Provider<PoolController>(
  (ref) => ref.watch(kitchenPoolProvider(ref.watch(_kitchenIdProvider)!).notifier),
);

/// The recipes in our pool; empty while they load.
final recipesProvider = Provider<List<Recipe>>((ref) => ref.watch(poolProvider).value ?? const []);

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
