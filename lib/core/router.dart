import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/share_inbox.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/login_screen.dart';
import '../features/household/household_controller.dart';
import '../features/household/loading_screen.dart';
import '../features/household/setup_screen.dart';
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
  static const loading = '/loading';
  static const setup = '/setup';

  /// Screens before you are in the app.
  static const gates = {login, loading, setup};

  static const pool = '/pool';
  static const plan = '/plan';
  static const list = '/list';
  static const kitchen = '/kitchen';
  static const week = '/week';
  static const import = '/import';
  static String importJob(String id) => '/import?job=$id';
  static const settings = '/settings';
  static String recipe(String id) => '/recipe/$id';
}

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever sign-in or the kitchen changes.
  final changes = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, _) => changes.value++);
  ref.listen(householdProvider, (_, _) => changes.value++);
  ref.onDispose(changes.dispose);

  // Signed out → login. Signed in → wait for the kitchen to load, then set
  // one up if there is none, else the app.
  String? gate(String location) {
    final signedIn = ref.read(authProvider).signedIn;
    final household = ref.read(householdProvider);
    final String target;
    if (!signedIn) {
      target = Routes.login;
    } else if (household.isLoading || household.hasError || !household.hasValue) {
      target = Routes.loading;
    } else if (household.value == null) {
      target = Routes.setup;
    } else {
      // In the app: anywhere except the gate screens.
      return Routes.gates.contains(location) ? Routes.pool : null;
    }
    return location == target ? null : target;
  }

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.pool,
    refreshListenable: changes,
    redirect: (context, state) => gate(state.matchedLocation),
    routes: [
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.loading, builder: (_, _) => const LoadingScreen()),
      GoRoute(path: Routes.setup, builder: (_, _) => const SetupScreen()),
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
        pageBuilder: (_, state) => MaterialPage(
          key: state.pageKey,
          fullscreenDialog: true,
          child: ImportScreen(
            jobId: state.uri.queryParameters['job'],
            shared: state.extra is SharedItem ? state.extra! as SharedItem : null,
          ),
        ),
      ),
      GoRoute(path: Routes.week, parentNavigatorKey: _rootKey, builder: (_, _) => const WeekScreen()),
      GoRoute(path: Routes.settings, parentNavigatorKey: _rootKey, builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
