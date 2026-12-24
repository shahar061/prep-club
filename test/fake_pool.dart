import 'dart:async';

import 'package:prep_club/data/models.dart';
import 'package:prep_club/data/pool_repository.dart';

/// Stands in for the server: every phone using it hears about every change.
class FakePoolServer implements PoolRepository {
  FakePoolServer([List<Recipe> recipes = const []]) : _recipes = List.of(recipes);

  final List<Recipe> _recipes;
  final _removed = <String>{};
  final _changes = StreamController<void>.broadcast();

  bool offline = false;
  int fetches = 0;
  int _nextId = 1;

  /// When set, reads take their answer now but deliver it once this completes.
  Completer<void>? slowReads;

  int get listeners => _changes.hasListener ? 1 : 0;

  void _check() {
    if (offline) throw const PoolFailure(PoolFailureKind.network);
  }

  @override
  Future<List<Recipe>> fetch(String kitchenId) async {
    fetches++;
    _check();
    final result = [
      for (final r in _recipes)
        if (!_removed.contains(r.id)) r,
    ];
    await slowReads?.future;
    return result;
  }

  @override
  Stream<void> changes(String kitchenId) => _changes.stream;

  @override
  Future<List<Recipe>> add(String kitchenId, List<Recipe> recipes) async {
    _check();
    final added = [for (final r in recipes) r.copyWith(id: 'server-${_nextId++}')];
    _recipes.insertAll(0, added);
    _changes.add(null);
    return added;
  }

  @override
  Future<void> setLoved(String recipeId, bool loved) => _change(recipeId, (r) => r.copyWith(loved: loved));

  @override
  Future<void> markCooked(String recipeId) => _change(recipeId, (r) => r.copyWith(timesCooked: r.timesCooked + 1));

  @override
  Future<void> setRemoved(String recipeId, bool removed) async {
    _check();
    removed ? _removed.add(recipeId) : _removed.remove(recipeId);
    _changes.add(null);
  }

  Future<void> _change(String id, Recipe Function(Recipe) change) async {
    _check();
    final i = _recipes.indexWhere((r) => r.id == id);
    _recipes[i] = change(_recipes[i]);
    _changes.add(null);
  }
}
