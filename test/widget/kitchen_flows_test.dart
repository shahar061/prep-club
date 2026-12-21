import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prep_club/data/backend.dart';
import 'package:prep_club/data/household_repository.dart';
import 'package:prep_club/features/settings/settings_controller.dart';

import '../helpers.dart';

/// Demo repository that can't reach the server until told to.
class _FlakyHouseholds extends DemoHouseholdRepository {
  _FlakyHouseholds(super.prefs);

  bool offline = true;

  @override
  Future<Household?> fetchMine(String userId) async {
    if (offline) throw const HouseholdFailure(HouseholdFailureKind.network);
    return super.fetchMine(userId);
  }
}

/// Scrolls to a widget, then taps it.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> openSettings(WidgetTester tester) async {
  await tapText(tester, 'Kitchen');
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('email sign-in asks for the code and rejects a wrong one', (tester) async {
    await pumpApp(tester, signedIn: false);
    await tapText(tester, 'Sign in with an email code');

    await tester.enterText(find.byKey(const Key('email')), 'not-an-email');
    await tapText(tester, 'Send code');
    expect(find.text("That email doesn't look right."), findsOneWidget);

    await tester.enterText(find.byKey(const Key('email')), 'dana@example.com');
    await tapText(tester, 'Send code');
    expect(find.text('We sent a code to dana@example.com'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '000000');
    await tapText(tester, 'Sign in');
    expect(find.textContaining("That code didn't work"), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '123456');
    await tapText(tester, 'Sign in');
    expect(find.text('Set up your kitchen'), findsOneWidget);
  });

  testWidgets('joining a partner\'s kitchen with their code', (tester) async {
    await pumpApp(tester, inKitchen: false);
    expect(find.text('Set up your kitchen'), findsOneWidget);

    await tapText(tester, "Join my partner's kitchen");
    await tester.enterText(find.byKey(const Key('name')), '');
    await tester.enterText(find.byKey(const Key('inviteCode')), 'prep-k7q2xm');
    await tapText(tester, 'Join kitchen');
    expect(find.text('Add your name first.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name')), 'Dana');
    await tester.enterText(find.byKey(const Key('inviteCode')), 'xx');
    await tapText(tester, 'Join kitchen');
    expect(find.textContaining('No kitchen has that code'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('inviteCode')), 'prep-k7q2xm');
    await tapText(tester, 'Join kitchen');
    expect(find.text('Our recipe pool'), findsOneWidget);

    await openSettings(tester);
    expect(find.text('Dana'), findsOneWidget);
    await tapText(tester, 'Our kitchen');
    expect(find.text('Dana (you)'), findsOneWidget);
    expect(find.text('Partner'), findsOneWidget);
  });

  testWidgets('a new kitchen shows its invite code first while waiting for a partner', (tester) async {
    await pumpApp(tester, inKitchen: false);
    await tester.enterText(find.byKey(const Key('kitchenName')), 'Saturday crew');
    await tapText(tester, 'Create kitchen');

    await tapText(tester, 'Kitchen');
    expect(find.text('PREP-DEMO42'), findsOneWidget);
    expect(find.text('Send this to your partner so you share one pool.'), findsOneWidget);
  });

  testWidgets('leaving the kitchen goes back to setup', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tapText(tester, 'Our kitchen');
    expect(find.text('PREP-K7Q2XM'), findsOneWidget);

    await tapText(tester, 'Leave this kitchen');
    await tapText(tester, 'Leave');
    expect(find.text('Set up your kitchen'), findsOneWidget);
  });

  testWidgets('signing out from Settings returns to login', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Sign out'), 300);
    await tapText(tester, 'Sign out');
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('a kitchen that fails to load can be retried', (tester) async {
    late _FlakyHouseholds repo;
    await pumpApp(
      tester,
      overrides: [householdRepositoryProvider.overrideWith((ref) => repo = _FlakyHouseholds(ref.watch(sharedPrefsProvider)))],
    );
    expect(find.text("Can't reach the server. Check your connection."), findsOneWidget);

    repo.offline = false;
    await tapText(tester, 'Try again');
    expect(find.text('Our recipe pool'), findsOneWidget);
  });
}
