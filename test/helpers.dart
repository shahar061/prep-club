import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prep_club/app.dart';
import 'package:prep_club/core/theme/app_theme.dart';
import 'package:prep_club/data/backend.dart';
import 'package:prep_club/features/import/import_controller.dart';
import 'package:prep_club/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A demo kitchen with the signed-in user and their partner.
const demoKitchenJson =
    '{"id":"demo-kitchen","name":"Our kitchen","inviteCode":"PREP-K7Q2XM",'
    '"members":[{"id":"demo-google","name":"Shahar"},{"id":"demo-partner","name":"Partner"}]}';

/// Boots the whole app on a phone-sized screen, in demo mode (no Supabase).
/// By default the user is signed in and already in a two-person kitchen.
Future<void> pumpApp(
  WidgetTester tester, {
  bool signedIn = true,
  bool inKitchen = true,
  String? language,
  List<Override> overrides = const [],
}) async {
  AppTheme.useGoogleFonts = false;
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    if (signedIn) 'demo.user': 'demo-google',
    if (signedIn) 'demo.name': 'Shahar',
    if (signedIn && inKitchen) 'demo.kitchen': demoKitchenJson,
    'settings.language': ?language,
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        importStepDelayProvider.overrideWithValue(Duration.zero),
        importPollProvider.overrideWithValue(const Duration(milliseconds: 10)),
        ...overrides,
      ],
      child: const PrepClubApp(),
    ),
  );
  await tester.pumpAndSettle();
}
