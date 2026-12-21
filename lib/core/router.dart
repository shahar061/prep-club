import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/auth_controller.dart';
import '../features/auth/login_screen.dart';
import '../features/import/import_screen.dart';
import '../features/kitchen/kitchen_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/pool/pool_screen.dart';
import '../features/recipe/recipe_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shopping/shopping_screen.dart';
import '../features/week/week_screen.dart';
import 'widgets/app_shell.dart';

abstract final class Routes {
  static const login = '/login';
  static const pool = '/pool';
  static const plan = '/plan';
  static const list = '/list';
  static const kitchen = '/kitchen';
  static const week = '/week';
  static const import = '/import';
  static const settings = '/settings';
  static String recipe(String id) => '/recipe/$id';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the sign-in state changes.
  final authChanges = ValueNotifier<bool>(ref.read(authProvider).signedIn);
  ref.listen(authProvider, (_, next) => authChanges.value = next.signedIn);
  ref.onDispose(authChanges.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.pool,
    refreshListenable: authChanges,
    redirect: (context, state) {
      final signedIn = authChanges.value;
      final atLogin = state.matchedLocation == Routes.login;
      if (!signedIn && !atLogin) return Routes.login;
      if (signedIn && atLogin) return Routes.pool;
      return null;
    },
    routes: [
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.pool, builder: (_, _) => const PoolScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.plan, builder: (_, _) => const PlanScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.list, builder: (_, _) => const ShoppingScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.kitchen, builder: (_, _) => const KitchenScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/recipe/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, state) => RecipeScreen(recipeId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.import,
        parentNavigatorKey: _rootKey,
        pageBuilder: (_, state) =>
            MaterialPage(fullscreenDialog: true, child: ImportScreen(initialUrl: state.uri.queryParameters['url'])),
      ),
      GoRoute(path: Routes.week, parentNavigatorKey: _rootKey, builder: (_, _) => const WeekScreen()),
      GoRoute(path: Routes.settings, parentNavigatorKey: _rootKey, builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
