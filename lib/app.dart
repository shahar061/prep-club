import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/settings_controller.dart';

class PrepClubApp extends ConsumerWidget {
  const PrepClubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final chosen = ref.watch(settingsProvider.select((s) => s.locale));

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: chosen,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Theme depends on the resolved locale (Hebrew swaps in Rubik), so it is
      // built inside the builder where the final locale is known.
      builder: (context, child) {
        final locale = Localizations.localeOf(context);
        return Theme(data: AppTheme.build(locale), child: child!);
      },
      theme: AppTheme.build(chosen ?? const Locale('en')),
    );
  }
}
