import 'dart:async';

import 'package:flutter/widgets.dart' show Color;
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../core/theme/app_colors.dart';
import 'models.dart';
import 'sample_data.dart';

enum PoolFailureKind { network, unknown }

class PoolFailure implements Exception {
  const PoolFailure(this.kind, [this.detail]);

  final PoolFailureKind kind;
  final String? detail;

  @override
  String toString() => 'PoolFailure($kind${detail == null ? '' : ': $detail'})';
}

/// Where a kitchen's recipes live.
abstract interface class PoolRepository {
  /// The kitchen's recipes, newest first, without removed ones.
  Future<List<Recipe>> fetch(String kitchenId);

  /// Fires when a recipe in the kitchen changes on the server, and whenever
  /// the live connection is (re)established, since changes made while it was
  /// down are not replayed.
  Stream<void> changes(String kitchenId);

  /// Saves new recipes and returns them as stored, with their server ids.
  Future<List<Recipe>> add(String kitchenId, List<Recipe> recipes);

  Future<void> setLoved(String recipeId, bool loved);

  Future<void> markCooked(String recipeId);

  /// Takes a recipe out of the pool, or puts it back.
  Future<void> setRemoved(String recipeId, bool removed);
}

class SupabasePoolRepository implements PoolRepository {
  SupabasePoolRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<Recipe>> fetch(String kitchenId) => _guard(() async {
    final rows = await _client
        .from('recipes')
        .select()
        .eq('kitchen_id', kitchenId)
        .isFilter('removed_at', null)
        .order('created_at', ascending: false)
        .order('id');
    return [for (final r in rows) recipeFromRow(r)];
  });

  @override
  Stream<void> changes(String kitchenId) {
    late final sb.RealtimeChannel channel;
    final controller = StreamController<void>(onCancel: () => _client.removeChannel(channel));
    void ping() {
      if (!controller.isClosed) controller.add(null);
    }

    channel = _client
        .channel('pool:$kitchenId')
        .onPostgresChanges(
          event: sb.PostgresChangeEvent.all,
          schema: 'public',
          table: 'recipes',
          filter: sb.PostgresChangeFilter(type: sb.PostgresChangeFilterType.eq, column: 'kitchen_id', value: kitchenId),
          callback: (_) => ping(),
        )
        // "subscribed" arrives before the server really follows the table; the
        // system event confirms that, so catch up then as well.
        .onSystemEvents((payload) {
          if (payload is Map && payload['status'] == 'ok') ping();
        })
        .subscribe((status, _) {
          if (status == sb.RealtimeSubscribeStatus.subscribed) ping();
        });
    return controller.stream;
  }

  @override
  Future<List<Recipe>> add(String kitchenId, List<Recipe> recipes) => _guard(() async {
    final rows = await _client.from('recipes').insert([for (final r in recipes) recipeToRow(r, kitchenId)]).select();
    return [for (final r in rows) recipeFromRow(r)];
  });

  @override
  Future<void> setLoved(String recipeId, bool loved) =>
      _guard(() => _client.from('recipes').update({'loved': loved}).eq('id', recipeId));

  @override
  Future<void> markCooked(String recipeId) =>
      _guard(() => _client.rpc<dynamic>('mark_recipe_cooked', params: {'recipe': recipeId}));

  @override
  Future<void> setRemoved(String recipeId, bool removed) => _guard(
    () => _client
        .from('recipes')
        .update({'removed_at': removed ? DateTime.now().toUtc().toIso8601String() : null})
        .eq('id', recipeId),
  );

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on sb.PostgrestException catch (e) {
      throw PoolFailure(PoolFailureKind.unknown, e.message);
    } on sb.AuthException catch (e) {
      throw PoolFailure(PoolFailureKind.unknown, e.message);
    } on Exception catch (e) {
      // Socket errors, timeouts and the like.
      throw PoolFailure(PoolFailureKind.network, '$e');
    }
  }
}

/// Demo mode: the sample recipes, kept in memory.
class DemoPoolRepository implements PoolRepository {
  final _recipes = List.of(sampleRecipes);
  final _removed = <String>{};
  int _nextId = 1;

  @override
  Future<List<Recipe>> fetch(String kitchenId) async => [
    for (final r in _recipes)
      if (!_removed.contains(r.id)) r,
  ];

  @override
  Stream<void> changes(String kitchenId) => const Stream.empty();

  @override
  Future<List<Recipe>> add(String kitchenId, List<Recipe> recipes) async {
    final added = [for (final r in recipes) r.copyWith(id: 'demo-${_nextId++}')];
    _recipes.insertAll(0, added);
    return added;
  }

  @override
  Future<void> setLoved(String recipeId, bool loved) async => _change(recipeId, (r) => r.copyWith(loved: loved));

  @override
  Future<void> markCooked(String recipeId) async =>
      _change(recipeId, (r) => r.copyWith(timesCooked: r.timesCooked + 1, isNew: false));

  @override
  Future<void> setRemoved(String recipeId, bool removed) async => removed ? _removed.add(recipeId) : _removed.remove(recipeId);

  void _change(String id, Recipe Function(Recipe) change) {
    final i = _recipes.indexWhere((r) => r.id == id);
    if (i >= 0) _recipes[i] = change(_recipes[i]);
  }
}

/// How long an uncooked recipe wears the NEW badge.
const _newFor = Duration(days: 7);

/// Reads a `recipes` row. Values this version doesn't know (written by a newer
/// app) fall back to a default instead of hiding the whole pool.
Recipe recipeFromRow(Map<String, dynamic> row, {DateTime? now}) {
  final timesCooked = row['times_cooked'] as int;
  final age = (now ?? DateTime.now()).difference(DateTime.parse(row['created_at'] as String));
  return Recipe(
    id: row['id'] as String,
    title: row['title'] as String,
    source: RecipeSource.values.asNameMap()[row['source']] ?? RecipeSource.manual,
    sourceUrl: row['source_url'] as String?,
    minutes: row['minutes'] as int,
    portions: row['portions'] as int,
    difficulty: Difficulty.values.asNameMap()[row['difficulty']] ?? Difficulty.easy,
    vegetarian: row['vegetarian'] as bool,
    freezes: row['freezes'] as bool,
    mainTag: row['main_tag'] as String?,
    color: _parseColor(row['color'] as String),
    ingredients: [for (final i in row['ingredients'] as List) _ingredientFromJson(i as Map)],
    steps: [for (final s in row['steps'] as List) '$s'],
    loved: row['loved'] as bool,
    timesCooked: timesCooked,
    isNew: timesCooked == 0 && age < _newFor,
  );
}

/// The columns a client may set on a new recipe; the server fills the rest.
Map<String, Object?> recipeToRow(Recipe r, String kitchenId) => {
  'kitchen_id': kitchenId,
  'title': r.title,
  'source': r.source.name,
  'source_url': r.sourceUrl,
  'minutes': r.minutes,
  'portions': r.portions,
  'difficulty': r.difficulty.name,
  'vegetarian': r.vegetarian,
  'freezes': r.freezes,
  'main_tag': r.mainTag,
  'color': '#${(r.color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
  'ingredients': [
    for (final i in r.ingredients)
      {'name': i.name, 'quantity': i.quantity, 'unit': i.unit, 'aisle': i.aisle.name, 'guessed': i.guessed},
  ],
  'steps': r.steps,
};

Ingredient _ingredientFromJson(Map<dynamic, dynamic> j) => Ingredient(
  name: '${j['name'] ?? ''}',
  quantity: (j['quantity'] as num?)?.toDouble(),
  unit: j['unit'] as String? ?? '',
  aisle: Aisle.values.asNameMap()[j['aisle']] ?? Aisle.other,
  guessed: j['guessed'] as bool? ?? false,
);

Color _parseColor(String hex) {
  final rgb = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  return rgb == null ? AppColors.sun : Color(0xFF000000 | rgb);
}
