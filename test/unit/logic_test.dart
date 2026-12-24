import 'package:flutter_test/flutter_test.dart';
import 'package:prep_club/data/models.dart';
import 'package:prep_club/data/recipes_repository.dart';
import 'package:prep_club/data/sample_data.dart';
import 'package:prep_club/features/import/import_controller.dart';
import 'package:prep_club/features/kitchen/kitchen_controller.dart';
import 'package:prep_club/features/settings/settings_controller.dart';

void main() {
  test('filterRecipes by text, ingredient and chip', () {
    expect(filterRecipes(sampleRecipes, const PoolQuery(text: 'orzo')).map((r) => r.id), ['lemon-orzo-bake']);
    expect(filterRecipes(sampleRecipes, const PoolQuery(text: 'feta')).map((r) => r.id), ['green-shakshuka']);
    expect(filterRecipes(sampleRecipes, const PoolQuery(filter: PoolFilter.veggie)).every((r) => r.vegetarian), isTrue);
    expect(filterRecipes(sampleRecipes, const PoolQuery(filter: PoolFilter.quick)).every((r) => r.minutes <= 30), isTrue);
    expect(filterRecipes(sampleRecipes, const PoolQuery(filter: PoolFilter.notTried)).every((r) => !r.tried), isTrue);
  });

  test('detectSource accepts Instagram and TikTok links only', () {
    expect(detectSource('https://www.instagram.com/reel/abc/'), RecipeSource.reel);
    expect(detectSource('https://vm.tiktok.com/xyz'), RecipeSource.tiktok);
    expect(detectSource('https://youtube.com/shorts/1'), isNull);
    expect(detectSource('instagram.com/reel/abc'), isNull);
    expect(detectSource('https://evilinstagram.com/reel'), isNull);
  });

  test('findLink picks the link out of what apps share', () {
    expect(
      findLink("Check out Dana's video! #orzo https://vm.tiktok.com/ZMabc/. Get the app: https://example.com"),
      'https://vm.tiktok.com/ZMabc/',
    );
    expect(findLink('https://www.instagram.com/reel/abc/?igsh=MWQ=='), 'https://www.instagram.com/reel/abc/?igsh=MWQ==');
    expect(findLink('https://youtube.com/shorts/1'), isNull);
    expect(findLink('dinner?'), isNull);
  });

  test('kitchen levels', () {
    expect(KitchenLevel.forXp(0).number, 1);
    expect(KitchenLevel.forXp(340).number, 4);
    expect(KitchenLevel.forXp(340).next!.minXp, 500);
    expect(KitchenLevel.forXp(99999).next, isNull);
  });

  test('daysUntil cook day', () {
    final monday = DateTime(2026, 12, 21);
    expect(daysUntil(DateTime.saturday, monday), 5);
    expect(daysUntil(DateTime.monday, monday), 0);
    expect(daysUntil(DateTime.sunday, monday), 6);
  });
}
