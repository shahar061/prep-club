import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prep_club/data/backend.dart';
import 'package:prep_club/data/models.dart';
import 'package:prep_club/data/pool_repository.dart';
import 'package:prep_club/data/recipes_repository.dart';
import 'package:prep_club/data/sample_data.dart';

import '../fake_pool.dart';

final _pool = kitchenPoolProvider('kitchen');

/// One partner's phone, connected to [server] with its pool open.
Future<ProviderContainer> phone(FakePoolServer server) async {
  final c = ProviderContainer.test(overrides: [poolRepositoryProvider.overrideWithValue(server)], retry: (_, _) => null);
  c.listen(_pool, (_, _) {});
  await c.read(_pool.future);
  return c;
}

List<String> titles(ProviderContainer c) => [for (final r in c.read(_pool).requireValue) r.title];

Recipe byId(ProviderContainer c, String id) => c.read(_pool).requireValue.firstWhere((r) => r.id == id);

void main() {
  final orzo = sampleRecipes.firstWhere((r) => r.id == 'lemon-orzo-bake');
  final curry = sampleRecipes.firstWhere((r) => r.id == 'chickpea-curry');

  test('a change on one phone shows up on the other', () async {
    final server = FakePoolServer([orzo]);
    final (mine, partners) = (await phone(server), await phone(server));

    final [added] = await mine.read(_pool.notifier).add([curry]);
    await pumpEventQueue();
    expect(titles(mine), [curry.title, orzo.title]);
    expect(titles(partners), [curry.title, orzo.title]);

    await partners.read(_pool.notifier).markCooked(added.id);
    await partners.read(_pool.notifier).setLoved(added.id, true);
    await pumpEventQueue();
    expect(byId(mine, added.id).timesCooked, 1);
    expect(byId(mine, added.id).loved, isTrue);

    await mine.read(_pool.notifier).remove(added.id);
    await pumpEventQueue();
    expect(titles(partners), [orzo.title]);

    await mine.read(_pool.notifier).restore(added.id);
    await pumpEventQueue();
    expect(titles(partners), [curry.title, orzo.title]);
  });

  test('a change that arrives during a read is not lost', () async {
    final server = FakePoolServer([orzo]);
    final mine = await phone(server);
    final partners = await phone(server);

    final gate = server.slowReads = Completer();
    unawaited(mine.read(_pool.notifier).refresh()); // reads the old pool, slowly
    await partners.read(_pool.notifier).setLoved(orzo.id, true);
    await pumpEventQueue();
    server.slowReads = null;
    gate.complete();
    await pumpEventQueue();
    expect(byId(mine, orzo.id).loved, isTrue);
  });

  test('a change during the very first read is not lost either', () async {
    final server = FakePoolServer([orzo]);
    final gate = server.slowReads = Completer();
    final opening = phone(server);
    await pumpEventQueue();
    await server.setLoved(orzo.id, true);
    await pumpEventQueue();
    server.slowReads = null;
    gate.complete();
    final mine = await opening;
    await pumpEventQueue();
    expect(byId(mine, orzo.id).loved, isTrue);
  });

  test('offline changes are undone and reported; the pool stays', () async {
    final server = FakePoolServer([orzo, curry]);
    final mine = await phone(server);
    server.offline = true;

    final pool = mine.read(_pool.notifier);
    await expectLater(pool.remove(orzo.id), throwsA(isA<PoolFailure>()));
    await expectLater(pool.add([curry]), throwsA(isA<PoolFailure>()));
    await pool.refresh();
    expect(titles(mine), [orzo.title, curry.title]);
  });

  test('closing the pool stops listening', () async {
    final server = FakePoolServer([orzo]);
    final mine = await phone(server);
    expect(server.listeners, 1);
    mine.dispose();
    await pumpEventQueue();
    expect(server.listeners, 0);
  });

  group('database rows', () {
    Map<String, dynamic> row(Recipe r) => {
      // Through JSON, as the server would send it.
      ...jsonDecode(jsonEncode(recipeToRow(r, 'kitchen'))) as Map<String, dynamic>,
      'id': 'uuid',
      'loved': false,
      'times_cooked': 0,
      'created_at': '2026-12-20T10:00:00+00:00',
    };
    final now = DateTime.utc(2026, 12, 24);

    test('recipes survive the round trip', () {
      for (final r in sampleRecipes) {
        final back = recipeFromRow(row(r), now: now);
        expect(recipeToRow(back, 'kitchen'), recipeToRow(r, 'kitchen'));
        expect(back.color.toARGB32(), r.color.toARGB32());
      }
    });

    test('NEW wears off after a week or the first time cooked', () {
      expect(recipeFromRow(row(orzo), now: now).isNew, isTrue);
      expect(recipeFromRow(row(orzo), now: DateTime.utc(2026, 12, 28)).isNew, isFalse);
      expect(recipeFromRow({...row(orzo), 'times_cooked': 1}, now: now).isNew, isFalse);
    });

    test('values from a newer app version fall back', () {
      final r = recipeFromRow({
        ...row(orzo),
        'source': 'youtube',
        'difficulty': 'chef',
        'ingredients': [
          {'name': 'Salt', 'aisle': 'spices'},
        ],
      }, now: now);
      expect(r.source, RecipeSource.manual);
      expect(r.difficulty, Difficulty.easy);
      expect(r.ingredients.single.aisle, Aisle.other);
      expect(r.ingredients.single.quantity, isNull);
    });
  });
}
