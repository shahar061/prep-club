import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prep_club/data/backend.dart';
import 'package:prep_club/data/sample_data.dart';

import '../fake_pool.dart';
import '../helpers.dart';

void main() {
  Future<void> pumpWith(WidgetTester tester, FakePoolServer server, {String? language}) =>
      pumpApp(tester, language: language, overrides: [poolRepositoryProvider.overrideWithValue(server)]);

  testWidgets('a recipe the partner adds appears while the pool is open', (tester) async {
    final server = FakePoolServer([sampleRecipes[1]]);
    await pumpWith(tester, server);
    expect(find.text('Lemon orzo bake'), findsNothing);

    await server.add('demo-kitchen', [sampleRecipes[2]]);
    await tester.pumpAndSettle();
    expect(find.text('Lemon orzo bake'), findsOneWidget);
  });

  testWidgets('a partner\'s new recipe does not bring back swiped cards', (tester) async {
    final server = FakePoolServer([sampleRecipes[4], sampleRecipes[2]]);
    await pumpWith(tester, server);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Miso salmon tray'), findsOneWidget);
    await tester.tap(find.byTooltip('Not this week'));
    await tester.pumpAndSettle();
    expect(find.text('Lemon orzo bake'), findsOneWidget);

    await server.add('demo-kitchen', [sampleRecipes[5]]);
    await tester.pumpAndSettle();
    expect(find.text('Miso salmon tray'), findsNothing);
    expect(find.text('Chickpea spinach curry'), findsOneWidget);
  });

  testWidgets('an empty pool offers starter recipes', (tester) async {
    await pumpWith(tester, FakePoolServer());
    expect(find.text('Your pool is empty'), findsOneWidget);
    // The sample menu's dishes aren't in this pool, so they don't count.
    expect(find.text('0 / 5'), findsOneWidget);

    await tester.ensureVisible(find.text('Start with 6 classics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start with 6 classics'));
    await tester.pumpAndSettle();
    expect(find.text('Green shakshuka'), findsOneWidget);
    expect(find.text('Your pool is empty'), findsNothing);
  });

  testWidgets('love, cook, remove and undo', (tester) async {
    final server = FakePoolServer([sampleRecipes[1], sampleRecipes[2]]);
    await pumpWith(tester, server);
    expect(find.text('1 / 5'), findsOneWidget);
    await tester.tap(find.text('Green shakshuka'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('We love this one'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Take back the love'), findsOneWidget);

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('We cooked it'));
    await tester.pumpAndSettle();
    expect(find.text('Cooked 4×'), findsOneWidget);

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from the pool'));
    await tester.pumpAndSettle();
    expect(find.text('Green shakshuka left the pool'), findsOneWidget);
    expect(find.text('Green shakshuka'), findsNothing);
    expect(find.text('0 / 5'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Green shakshuka'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
  });

  testWidgets('a failed save says so and keeps the import draft', (tester) async {
    final server = FakePoolServer([sampleRecipes[1]]);
    await pumpWith(tester, server);
    await tester.tap(find.byTooltip('Add a recipe from a link'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'https://www.instagram.com/reel/abc/');
    await tester.pump();
    await tester.tap(find.text('Cook it up'));
    await tester.pumpAndSettle();

    server.offline = true;
    await tester.ensureVisible(find.text('Save to our pool'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to our pool'));
    await tester.pumpAndSettle();
    expect(find.text("Can't reach the server. Check your connection."), findsOneWidget);
    expect(find.text('Spicy peanut noodles'), findsOneWidget);
  });

  testWidgets('a pool that fails to load can be retried', (tester) async {
    final server = FakePoolServer([sampleRecipes[1]])..offline = true;
    await pumpWith(tester, server);
    expect(find.text("Can't reach the server. Check your connection."), findsOneWidget);

    server.offline = false;
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Green shakshuka'), findsOneWidget);
  });

  testWidgets('recipe actions fit in Hebrew', (tester) async {
    await pumpWith(tester, FakePoolServer([sampleRecipes[2]]), language: 'he');
    await tester.tap(find.text('Lemon orzo bake'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('עוד'));
    await tester.pumpAndSettle();
    expect(find.text('הסרה מהמאגר'), findsOneWidget);
  });
}
