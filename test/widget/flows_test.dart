import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  testWidgets('signed out users land on the login screen and can sign in', (tester) async {
    await pumpApp(tester, signedIn: false);
    expect(find.text('Prep Club'), findsOneWidget);

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    // No kitchen yet: set one up, with the Google name prefilled.
    expect(find.text('Set up your kitchen'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Shahar'), findsOneWidget);

    await tester.tap(find.text('Create kitchen'));
    await tester.pumpAndSettle();
    expect(find.text('Our recipe pool'), findsOneWidget);
    expect(find.text('Crispy gochujang chicken'), findsOneWidget);
  });

  testWidgets('Hebrew switches the app to right-to-left', (tester) async {
    await pumpApp(tester, language: 'he');
    expect(find.text('מאגר המתכונים שלנו'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('מאגר המתכונים שלנו')));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('language can be changed in Settings', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Kitchen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('עברית'));
    await tester.pumpAndSettle();
    expect(find.text('הגדרות'), findsOneWidget);
  });

  testWidgets('swiping yes on a dish the partner liked is a match', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Lemon orzo bake'), findsOneWidget);

    await tester.tap(find.byTooltip("Yes, let's cook it"));
    await tester.pumpAndSettle();
    expect(find.text("It's a match!"), findsOneWidget);
    expect(find.text('3 of 5 picked'), findsOneWidget);

    await tester.tap(find.text('See the menu'));
    await tester.pumpAndSettle();
    expect(find.text('Lemon orzo bake'), findsOneWidget);
  });

  testWidgets('importing a reel adds it to the pool', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Add a recipe from a link'));
    await tester.pumpAndSettle();

    expect(find.text('Add a recipe'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'https://www.youtube.com/watch?v=1');
    await tester.pump();
    expect(find.text('Cook it up'), findsOneWidget);
    await tester.tap(find.text('Cook it up'));
    await tester.pumpAndSettle();
    expect(find.text("That link isn't from Instagram or TikTok."), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'https://www.instagram.com/reel/abc/');
    await tester.tap(find.text('Cook it up'));
    await tester.pumpAndSettle();
    expect(find.text('Spicy peanut noodles'), findsOneWidget);

    await tester.ensureVisible(find.text('Save to our pool'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to our pool'));
    await tester.pumpAndSettle();
    expect(find.text('Spicy peanut noodles'), findsOneWidget);
    expect(find.text('Add to next week'), findsOneWidget);
  });

  testWidgets('shopping list ticks items off', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 of'), findsOneWidget);

    await tester.tap(find.text('Chicken thighs'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 of'), findsOneWidget);
  });
}
