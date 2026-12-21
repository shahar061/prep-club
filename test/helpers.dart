import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:prep_club/app.dart';
import 'package:prep_club/core/theme/app_theme.dart';
import 'package:prep_club/features/import/import_controller.dart';
import 'package:prep_club/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Boots the whole app on a phone-sized screen.
Future<void> pumpApp(WidgetTester tester, {bool signedIn = true, String? language}) async {
  AppTheme.useGoogleFonts = false;
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({
    if (signedIn) 'auth.signedIn': true,
    if (signedIn) 'auth.method': 'google',
    'settings.language': ?language,
  });
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        importStepDelayProvider.overrideWithValue(const Duration(milliseconds: 10)),
      ],
      child: const PrepClubApp(),
    ),
  );
  await tester.pumpAndSettle();
}
